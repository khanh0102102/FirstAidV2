import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/features/home/presentation/mobile_shell.dart';
import 'package:mobile/features/knowledge/data/android_lesson_scanner.dart';
import 'package:mobile/features/knowledge/presentation/lesson_card.dart';

// Replace only the OS picker with real pixels captured from the application.
class _ScreenScan extends AndroidLessonScanner {
  late Uint8List screenshot;
  @override
  Future<String?> readFromGallery() async {
    final text = await recognize(screenshot).catchError((Object error) {
      debugPrint('Screen recognition failed $error');
      throw error;
    });
    debugPrint(
      'ML Kit catalogue screenshot: ${text.split('\n').where((line) => line.toLowerCase().contains("cam")).toList()}',
    );
    return text;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Android ML Kit reads a rendered catalogue title offline', (
    tester,
  ) async {
    final scanner = _ScreenScan();
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MyApp(scanner: scanner),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomNavigation),
        matching: find.text('Kiến thức'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'cam');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final card = find.byType(LessonCard).first;
    await tester.scrollUntilVisible(
      card,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(tester.element(card), alignment: .5);
    await tester.pumpAndSettle();
    expect(find.text('Chảy máu cam'), findsOneWidget);
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 3);
    scanner.screenshot = (await image.toByteData(
      format: ui.ImageByteFormat.png,
    ))!.buffer.asUint8List();
    image.dispose();
    await tester.scrollUntilVisible(
      find.byTooltip('Xóa tìm kiếm'),
      -160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byTooltip('Xóa tìm kiếm'));
    await tester.pumpAndSettle();
    expect(find.text('24 bài hướng dẫn'), findsOneWidget);
    await tester.tap(find.byTooltip('Quét tên bài từ ảnh trên thiết bị'));
    for (var tick = 0; tick < 100; tick++) {
      await tester.pump(const Duration(milliseconds: 150));
      if (find.byType(SimpleDialog).evaluate().isNotEmpty ||
          find.byType(SnackBar).evaluate().isNotEmpty) {
        break;
      }
    }
    await tester.pumpAndSettle();
    final choice = find.descendant(
      of: find.byType(SimpleDialog),
      matching: find.text('Chảy máu cam'),
    );
    expect(choice, findsOneWidget);
    await tester.tap(choice);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'Chảy máu cam',
    );
    expect(find.text('1 bài hướng dẫn'), findsOneWidget);
    debugPrint(
      'FIRSTAID_V2_MLKIT captured=${scanner.screenshot.length} catalogue=24 matches=1 selection=verified',
    );
  });
}
