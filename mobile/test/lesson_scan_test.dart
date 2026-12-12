import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/knowledge/domain/lesson_scan.dart';
import 'package:mobile/features/knowledge/presentation/scan_button.dart';

class _Scanner implements LessonScanner {
  @override
  bool get available => true;
  final result = Completer<String?>();
  @override
  Future<String?> readFromGallery() => result.future;
}

void main() {
  test(
    'Only whole catalogue titles survive, with case and accents normalized',
    () {
      const titles = ['Chó cắn', 'Chảy máu cam'];
      expect(
        ScanLessonTitles.matches('CHO CAN!\nunknown instruction', titles),
        ['Chó cắn'],
      );
      expect(ScanLessonTitles.matches('chó cảnh', titles), isEmpty);
      expect(ScanLessonTitles.matches('unknown text', titles), isEmpty);
    },
  );

  for (final cancel in [true, false]) {
    testWidgets(
      'Ignore late OCR after cancel or recover after failure (cancel=$cancel)',
      (tester) async {
        final source = _Scanner();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ScanButton(
                scanner: source,
                titles: const ['Chó cắn'],
                onSelected: (_) => fail('Unconfirmed title'),
              ),
            ),
          ),
        );
        await tester.tap(find.byType(IconButton));
        await tester.pump();
        if (cancel) {
          await tester.tap(find.byTooltip('Hủy quét'));
          source.result.complete('Chó cắn');
        } else {
          source.result.completeError(TimeoutException('timeout'));
        }
        await tester.pumpAndSettle();
        expect(find.byType(SimpleDialog), findsNothing);
        expect(find.byIcon(Icons.document_scanner_outlined), findsOneWidget);
        if (!cancel) {
          expect(find.textContaining('Chưa đọc được ảnh'), findsOneWidget);
        }
      },
    );
  }
}
