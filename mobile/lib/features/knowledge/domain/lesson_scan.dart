import '../../first_aid/domain/search.dart';

abstract interface class LessonScanner {
  bool get available;
  Future<String?> readFromGallery();
}

/// Only catalogue titles can cross the boundary into the UI.
class ScanLessonTitles {
  const ScanLessonTitles(this.scanner);
  final LessonScanner scanner;

  Future<List<String>?> call(Iterable<String> titles) async {
    final text = await scanner.readFromGallery();
    return text == null ? null : matches(text, titles);
  }

  static List<String> matches(String text, Iterable<String> titles) {
    String normalize(String value) => searchKey(value)
        .replaceAll(RegExp(r'[\u0300-\u036f]'), '')
        .replaceAll(RegExp('[^a-z0-9]+'), ' ')
        .trim();
    final document = ' ${normalize(text)} ';
    return titles
        .where((title) {
          final key = normalize(title);
          return key.isNotEmpty && document.contains(' $key ');
        })
        .toSet()
        .toList(growable: false);
  }
}
