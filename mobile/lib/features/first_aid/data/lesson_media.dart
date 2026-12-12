import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../core/network/app_services.dart';
import '../domain/media.dart';
import '../../../core/storage/snapshot_store.dart';

class LessonMediaSource implements LessonMedia {
  LessonMediaSource(this.api, {this.cache});
  final ContentCache? cache;
  final PublicApi api;
  @override
  Future<Uint8List?> read(String id) async {
    if (!RegExp(r'^[a-f0-9-]{36}$').hasMatch(id)) {
      return null;
    }
    final saved = await cache?.image(id);
    if (saved != null) return saved;
    if (api.baseUrl.isEmpty) return null;
    final response = await api.dio.get<List<int>>(
      '/media/$id',
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: false,
        validateStatus: (s) => s == 200,
      ),
    );
    final data = response.data!;
    if (data.length > 5 * 1024 * 1024 ||
        data.length < 8 ||
        !(data[0] == 137 && data[1] == 80 && data[2] == 78 && data[3] == 71 ||
            data[0] == 255 && data[1] == 216 && data[2] == 255)) {
      throw const FormatException('Invalid image');
    }
    return Uint8List.fromList(data);
  }
}
