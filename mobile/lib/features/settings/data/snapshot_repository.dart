import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'supabase_feed.dart';
import '../../first_aid/data/lesson_media.dart';
import '../../first_aid/data/reference_content_repository.dart';
import '../../../core/network/app_services.dart';
import '../../../core/storage/snapshot_store.dart';
import '../../../core/storage/bundled_snapshot.dart';
import '../domain/content.dart';

class SnapshotRepository implements ContentRepository {
  SnapshotRepository({required this.api, required this.store, this.feed});
  final SupabaseFeed? feed;
  final PublicApi api;
  final SnapshotStore store;

  @override
  Future<Catalogue> load() async {
    Map<String, dynamic>? saved;
    try {
      final text = await store.read();
      if (text != null && !kDebugMode && text.length > 65536) {
        return await compute(_decodeLocal, text);
      }
      if (text != null) saved = jsonDecode(text) as Map<String, dynamic>;
      if (saved != null) {
        return _catalogue(validateSnapshot(saved), saved);
      }
    } catch (_) {
      saved = null;
    }
    final data = await BundledSnapshot.load();
    final library =
        (data['schema_version'] == 1 || data.containsKey('region_code')) &&
            data['region_code'] != AppEnvironment.regionCode
        ? LibraryMapper.fromSnapshot({...data, 'facilities': <dynamic>[]})
        : validateSnapshot(data);
    if (data['region_code'] == AppEnvironment.regionCode) {
      try {
        await store.replace(jsonEncode(data));
      } catch (_) {
        // The validated shipped data remains readable if storage is unavailable.
      }
    }

    return _catalogue(library, data);
  }

  static Catalogue _decodeLocal(String text) {
    final data = jsonDecode(text) as Map<String, dynamic>;
    return _catalogue(validateSnapshot(data), data);
  }

  static Catalogue _catalogue(
    ReferenceLibrary library,
    Map<String, dynamic> data,
  ) => Catalogue(
    library,
    data['data_version'] as String,
    data['generated_at'] as String,
    data['_downloaded_at'] as String?,
    data['_cloud_revision'] as int?,
  );
  static ReferenceLibrary validateSnapshot(Map<String, dynamic> data) {
    if (![1, 2].contains(data['schema_version'])) {
      throw const FormatException('Unsupported snapshot schema');
    }
    if ((data['data_version'] as String? ?? '').isEmpty ||
        DateTime.tryParse(data['generated_at'] as String? ?? '') == null ||
        ((data['schema_version'] == 1 || data.containsKey('region_code')) &&
            data['region_code'] != AppEnvironment.regionCode)) {
      throw const FormatException('Invalid snapshot metadata');
    }
    final config = data['app_config'] as Map;
    if (config['locale'] != 'vi-VN' || config['emergency_number'] != '115') {
      throw const FormatException('Unsupported local configuration');
    }
    // V1 directory fields are ignored; they are outside the education scope.
    if (data['schema_version'] == 1) data['facilities'] = <dynamic>[];
    return LibraryMapper.fromSnapshot(data);
  }

  Future<T> _retry<T>(Future<T> Function() run) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await run();
      } on DioException catch (error) {
        final status = error.response?.statusCode;
        if (attempt >= 2 ||
            error.type == DioExceptionType.cancel ||
            (status != null && status < 500 && status != 429)) {
          rethrow;
        }
        await Future<void>.delayed(Duration(milliseconds: 250 << attempt));
      }
    }
  }

  Future<Map<String, dynamic>?> _fetch(Catalogue before) async {
    final cloud = feed ?? SupabaseFeed.configured();
    if (cloud != null) return cloud.fetch(before.cloudRevision);
    final response = await api.get(
      '/offline-snapshot',
      query: {
        'region_code': AppEnvironment.regionCode,
        if (const bool.fromEnvironment('FIRSTAID_SNAPSHOT_V2'))
          'schema_version': 2,
      },
      headers: {
        if (before.downloadedAt != null) 'If-None-Match': '"${before.version}"',
      },
    );
    if (response.statusCode == 304) {
      if (before.downloadedAt == null) {
        throw const FormatException('No downloaded snapshot');
      }
      return null;
    }
    final data = Map<String, dynamic>.from(
      (response.data as Map)['data'] as Map,
    );
    data.remove('_cloud_revision');
    final etag = response.headers.value('etag');
    if (etag != null && etag != '"${data['data_version']}"') {
      throw const FormatException('Snapshot version does not match ETag');
    }
    return data;
  }

  @override
  Future<Catalogue?> refresh(Catalogue before) async {
    final previous = await store.read();
    if (previous != null &&
        (jsonDecode(previous) as Map)['data_version'] != before.version) {
      throw StateError('Local content has changed');
    }
    final data = await _retry(() => _fetch(before));
    if (data == null) return null;
    final library = kDebugMode
        ? validateSnapshot(data)
        : await compute(validateSnapshot, data);
    if (data['data_version'] == before.version && before.downloadedAt != null) {
      return null;
    }
    data['_downloaded_at'] = DateTime.now().toUtc().toIso8601String();
    final next = _catalogue(library, data);
    before.validateSuccessor(next);
    final cache = store;
    if (cache is ContentCache) {
      final media = LessonMediaSource(api, cache: cache);
      final ids = {
        for (final a in library.articles)
          for (final step in a.steps)
            for (final img in step.images) img['media_id'] as String,
      };
      final images = <String, Uint8List>{};
      var total = 0;
      for (final id in ids) {
        final bytes = await _retry(() => media.read(id));
        if (bytes == null || (total += bytes.length) > 48 * 1024 * 1024) {
          throw const FormatException('Offline media unavailable');
        }
        images[id] = bytes;
      }
      await cache.commit(previous, jsonEncode(data), images);
    } else {
      await store.replace(jsonEncode(data));
    }
    return next;
  }
}
