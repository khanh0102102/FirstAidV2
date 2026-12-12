import 'dart:typed_data';

abstract interface class LessonMedia {
  Future<Uint8List?> read(String id);
}
