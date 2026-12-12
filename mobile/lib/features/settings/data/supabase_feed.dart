import 'package:dio/dio.dart';

/// Dedicated public PostgREST projection. Never send the Node client's cookies.
class SupabaseFeed {
  SupabaseFeed(String url, String key, {Dio? client})
    : _client = client ?? Dio(),
      _key = key,
      _url = url {
    final origin = Uri.parse(url);
    if (origin.scheme != 'https' ||
        origin.origin != url ||
        !origin.host.endsWith('.supabase.co') ||
        origin.userInfo.isNotEmpty ||
        !key.startsWith('sb_publishable_')) {
      throw const FormatException(
        'Expected a Supabase HTTPS origin and a publishable key',
      );
    }
  }
  static SupabaseFeed? configured() {
    const url = String.fromEnvironment('SUPABASE_URL');
    const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
    if (url.isEmpty && key.isEmpty) return null;
    return SupabaseFeed(url, key);
  }

  final String _key, _url;
  final Dio _client;
  Future<Map<String, dynamic>?> fetch(int? revision) async {
    final token = CancelToken();
    final response = await _client
        .get<List<dynamic>>(
          '$_url/rest/v1/firstaid_v2_feed',
          queryParameters: {
            'id': 'eq.1',
            'select': 'revision,version,payload',
            if (revision != null) 'revision': 'gt.$revision',
          },
          options: Options(
            headers: {'apikey': _key, 'Cache-Control': 'no-cache'},
            followRedirects: false,
            receiveTimeout: const Duration(seconds: 15),
          ),
          cancelToken: token,
        )
        .timeout(
          const Duration(seconds: 20),
          onTimeout: () {
            token.cancel();
            throw DioException.connectionTimeout(
              timeout: const Duration(seconds: 20),
              requestOptions: RequestOptions(),
            );
          },
        );
    final rows = response.data!;
    if (rows.isEmpty && revision != null) return null;
    if (rows.length != 1) throw const FormatException('Missing cloud snapshot');
    final row = rows.single as Map;
    final next = row['revision'];
    final payload = Map<String, dynamic>.from(row['payload'] as Map);
    if (next is! int ||
        next <= 0 ||
        next <= (revision ?? 0) ||
        payload['schema_version'] != 2 ||
        row['version'] != payload['data_version'] ||
        !RegExp(r'^v2-[a-f0-9]{32}$').hasMatch(row['version'] as String)) {
      throw const FormatException('Invalid or stale publication');
    }
    return {...payload, '_cloud_revision': next};
  }
}
