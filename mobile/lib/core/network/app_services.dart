import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'api_client.dart';

abstract final class AppEnvironment {
  static const chatTimeoutSeconds = int.fromEnvironment(
    'AI_CHAT_TIMEOUT_SECONDS',
    defaultValue: 40,
  );
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kDebugMode ? 'http://10.0.2.2:8280/api/v1' : '',
  );
  static const regionCode = String.fromEnvironment(
    'PILOT_REGION_CODE',
    defaultValue: 'VN-DN',
  );
}

class OfflineException implements Exception {}

class ServiceUnavailable implements Exception {}

class NetworkStatus {
  Future<bool> isOnline() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return !result.contains(ConnectivityResult.none);
    } on MissingPluginException {
      // Connectivity is a hint; the HTTP timeout remains the final boundary.
      return true;
    } on PlatformException {
      return true;
    }
  }
}

class PublicApi {
  PublicApi({
    Dio? client,
    this.baseUrl = AppEnvironment.apiBaseUrl,
    NetworkStatus? network,
  }) : dio = client ?? ApiClient(baseUrl: baseUrl).dio,
       network = network ?? NetworkStatus();
  final Dio dio;
  final String baseUrl;
  final NetworkStatus network;
  Future<void> _ready() async {
    if (!await network.isOnline()) throw OfflineException();
    if (baseUrl.isEmpty) throw ServiceUnavailable();
  }

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? headers,
  }) async {
    await _ready();
    return dio
        .get(
          path,
          queryParameters: query,
          options: Options(
            headers: headers,
            validateStatus: (s) => s == 200 || s == 304,
          ),
        )
        .timeout(const Duration(seconds: 15));
  }

  Future<Map<String, dynamic>> askImage(
    Map<String, dynamic> request,
    Uint8List bytes,
    String mime, {
    CancelToken? cancelToken,
  }) async {
    await _ready();
    final form = FormData.fromMap({
      'request': MultipartFile.fromString(
        jsonEncode(request),
        contentType: DioMediaType('application', 'json'),
      ),
      'image': MultipartFile.fromBytes(
        bytes,
        filename: mime == 'image/png' ? 'image.png' : 'image.jpg',
        contentType: DioMediaType.parse(mime),
      ),
    });
    final response = await dio
        .post(
          '/assistant/query-with-image',
          data: form,
          cancelToken: cancelToken,
          options: Options(receiveTimeout: const Duration(seconds: 40)),
        )
        .timeout(const Duration(seconds: 40));
    return Map<String, dynamic>.from((response.data as Map)['data'] as Map);
  }

  Future<Map<String, dynamic>> askStream(
    Map<String, dynamic> request,
    CancelToken token,
    void Function(String) progress,
  ) async {
    await _ready();
    final response = await dio.post<ResponseBody>(
      '/assistant/query-stream',
      data: request,
      cancelToken: token,
      options: Options(
        responseType: ResponseType.stream,
        followRedirects: false,
        receiveTimeout: const Duration(
          seconds: AppEnvironment.chatTimeoutSeconds,
        ),
      ),
    );
    if (!(response.headers.value('content-type') ?? '').startsWith(
      'application/x-ndjson',
    )) {
      throw const FormatException('Expected NDJSON');
    }
    return parseEvents(response.data!.stream, progress);
  }

  static Future<Map<String, dynamic>> parseEvents(
    Stream<List<int>> bytes,
    void Function(String) progress,
  ) async {
    int size = 0;
    Map<String, dynamic>? answer;
    final bounded = bytes.map((chunk) {
      size += chunk.length;
      if (size > 1024 * 1024) throw const FormatException('Oversized stream');
      return chunk;
    });
    await for (final line
        in bounded.transform(utf8.decoder).transform(const LineSplitter())) {
      final record = jsonDecode(line) as Map<String, dynamic>;
      if (answer != null || record.length != 1) {
        throw const FormatException('Invalid AI event');
      }
      if (record['data'] is Map<String, dynamic>) {
        answer = record['data'] as Map<String, dynamic>;
      } else if (const {
        'retrieving',
        'generating',
        'receiving',
        'verifying',
        'checking_sources',
      }.contains(record['stage'])) {
        progress(record['stage'] as String);
      } else {
        throw const FormatException('Unknown stage');
      }
    }
    return answer ?? (throw const FormatException('Truncated AI stream'));
  }

  Future<Map<String, dynamic>> ask(Map<String, dynamic> request) async {
    await _ready();
    final response = await dio
        .post(
          '/assistant/query',
          data: request,
          options: Options(
            receiveTimeout: const Duration(
              seconds: AppEnvironment.chatTimeoutSeconds,
            ),
          ),
        )
        .timeout(const Duration(seconds: AppEnvironment.chatTimeoutSeconds));
    return Map<String, dynamic>.from((response.data as Map)['data'] as Map);
  }
}
