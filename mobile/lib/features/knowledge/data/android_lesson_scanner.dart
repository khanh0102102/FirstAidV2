import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../assistant/data/learning_image_picker.dart';
import '../domain/lesson_scan.dart';

class AndroidLessonScanner implements LessonScanner {
  static const _channel = MethodChannel('vn.firstaid.community.v2/lesson_ocr');
  @override
  bool get available =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<String?> readFromGallery() async {
    final image = await LearningImagePicker().pick();
    return image == null ? null : recognize(image.bytes);
  }

  Future<String> recognize(Uint8List image) async {
    final text = await _channel
        .invokeMethod<String>('read', image)
        .timeout(const Duration(seconds: 12));
    if (text == null) throw const FormatException('Không đọc được ảnh.');
    return text;
  }
}
