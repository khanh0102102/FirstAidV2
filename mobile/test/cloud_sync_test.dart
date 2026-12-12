import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/network/app_services.dart';
import 'package:mobile/core/storage/snapshot_store.dart';
import 'package:mobile/features/settings/data/snapshot_repository.dart';
import 'package:mobile/features/settings/data/supabase_feed.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'support/mobile_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('Cloud test rejects privileged keys and arbitrary endpoints', () {
    expect(
      () => SupabaseFeed('https://example.supabase.co', 'sb_secret_invalid'),
      throwsFormatException,
    );
    expect(
      () => SupabaseFeed('https://example.invalid', 'sb_publishable_invalid'),
      throwsFormatException,
    );
  });
  test(
    'PostgREST protocol retries, protects local revision, handles withdrawal and restart',
    () async {
      final dio = Dio();
      final version = 'v2-${'a' * 32}';
      var revision = 2, attempts = 0;
      final data = testSnapshot(version: version)..['schema_version'] = 2;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            attempts++;
            expect(options.headers['apikey'], 'sb_publishable_test');
            if (attempts == 1) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                ),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: options,
                data: [
                  {
                    'revision': revision,
                    'version': data['data_version'],
                    'payload': data,
                  },
                ],
              ),
            );
          },
        ),
      );
      final feed = SupabaseFeed(
        'https://example.supabase.co',
        'sb_publishable_test',
        client: dio,
      );
      final store = MemoryStore();
      final repo = SnapshotRepository(api: FakeApi(), store: store, feed: feed);
      final start = await repo.load();
      final shipped = store.snapshot;
      await expectLater(repo.refresh(start), throwsFormatException);
      expect(attempts, 2);
      expect(store.snapshot, shipped);
      data['generated_at'] = '2026-11-10T00:00:00Z';
      final first = (await repo.refresh(start))!;
      final saved = store.snapshot;
      revision = 1;
      await expectLater(repo.refresh(first), throwsFormatException);
      expect(store.snapshot, saved);
      revision = 3;
      data['data_version'] = 'v2-${'b' * 32}';
      data['articles'].removeLast();
      await repo.refresh(first);
      expect((await repo.load()).library.articles.length, 23);
      expect((await repo.load()).cloudRevision, 3);
    },
  );
  test(
    'SQLite commits gallery and content together and rejects concurrent stale writes',
    () async {
      final dir = await Directory.systemTemp.createTemp('firstaid-v2-test-');
      final cache = SqliteSnapshotStore(
        factory: databaseFactoryFfi,
        path: '${dir.path}/db',
      );
      addTearDown(() async {
        await cache.close();
        await dir.delete(recursive: true);
      });
      final bytes = File('assets/illustrations/cold.png').readAsBytesSync();
      await cache.commit(null, 'a', {'cold': bytes});
      await cache.close();
      expect(await cache.image('cold'), bytes);
      await expectLater(cache.commit(null, 'b', {}), throwsStateError);
      expect(await cache.read(), 'a');
      expect(await cache.image('cold'), bytes);
      final db = await databaseFactoryFfi.openDatabase(cache.path);
      await db.execute(
        "CREATE TRIGGER fail BEFORE INSERT ON snapshot BEGIN SELECT RAISE(ABORT,'disk'); END",
      );
      await expectLater(
        cache.commit('a', 'b', {'other': Uint8List(1)}),
        throwsA(anything),
      );
      expect(await cache.image('cold'), bytes);
      expect(await cache.image('other'), isNull);
      await db.execute('DROP TRIGGER fail');
      await cache.commit('a', 'b', {});
      expect(await cache.image('cold'), isNull);
      expect(await cache.read(), 'b');
    },
  );
  test(
    'Live Supabase to SQLite to offline reopen',
    () async {
      final dir = await Directory.systemTemp.createTemp('firstaid-v2-live-');
      final cache = SqliteSnapshotStore(
        factory: databaseFactoryFfi,
        path: '${dir.path}/db',
      );
      addTearDown(() async {
        await cache.close();
        await dir.delete(recursive: true);
      });
      final repo = SnapshotRepository(
        api: PublicApi(),
        store: cache,
        feed: SupabaseFeed.configured()!,
      );
      final result = (await repo.refresh(await repo.load()))!;
      expect(result.cloudRevision, greaterThan(0));
      expect(await repo.refresh(result), isNull);
      await cache.close();
      expect((await repo.load()).version, result.version);
      expect(jsonDecode((await cache.read())!)['data_version'], result.version);
    },
    skip: const String.fromEnvironment('SUPABASE_URL').isEmpty
        ? 'Needs dedicated Supabase project'
        : false,
  );
}
