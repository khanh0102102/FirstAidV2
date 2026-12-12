import 'dart:convert';
import 'dart:ui' show FrameTiming;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mobile/app.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/settings/presentation/content_update_cubit.dart';
import 'package:mobile/features/home/presentation/mobile_shell.dart';
import 'package:mobile/features/knowledge/presentation/lesson_card.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Profile primary journeys against the 60 Hz budget', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final catalogue = tester
        .element(find.byType(AppBottomNavigation))
        .read<ContentUpdateCubit>();
    if (catalogue.state.status == UpdateStatus.loading) {
      await catalogue.stream.firstWhere(
        (s) => s.status != UpdateStatus.loading,
      );
    }
    expect(catalogue.state.library, isNotNull);
    await tester.pumpAndSettle();
    // FrameTiming is delivered in batches. Drain startup frames before the first tap.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    final reports = <String, dynamic>{};
    Future<void> measure(String name, Future<void> Function() journey) async {
      final timings = <FrameTiming>[];
      void collect(List<FrameTiming> batch) => timings.addAll(batch);
      binding.addTimingsCallback(collect);
      try {
        await journey();
        await tester.pumpAndSettle();
        await Future<void>.delayed(const Duration(milliseconds: 1200));
      } finally {
        binding.removeTimingsCallback(collect);
      }
      expect(
        timings.length,
        greaterThan(10),
        reason: 'Insufficient real frames for $name',
      );
      final ui = timings.map((t) => t.buildDuration.inMicroseconds).toList()
        ..sort();
      final gpu = timings.map((t) => t.rasterDuration.inMicroseconds).toList()
        ..sort();
      final index = (timings.length * .95).ceil() - 1;
      reports[name] = {
        'frames': timings.length,
        'ui_p95_us': ui[index],
        'raster_p95_us': gpu[index],
        'over_16667_us': timings
            .where(
              (t) =>
                  t.buildDuration.inMicroseconds > 16667 ||
                  t.rasterDuration.inMicroseconds > 16667,
            )
            .length,
      };
    }

    Future<void> tab(String label) async {
      await tester.tap(
        find.descendant(
          of: find.byType(AppBottomNavigation),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
    }

    await measure('navigation', () async {
      for (final name in ['Kiến thức', 'Hỏi đáp', 'Trang chủ', 'Kiến thức']) {
        await tab(name);
      }
    });
    await measure('scroll_search', () async {
      for (final dy in [-520.0, -520.0, 520.0, 520.0]) {
        await tester.fling(find.byType(ListView).first, Offset(0, dy), 800);
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byType(TextField).first, 'cho can');
      await tester.pumpAndSettle();
    });
    await measure('article', () async {
      await tester.scrollUntilVisible(
        find.byType(LessonCard).first,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(LessonCard).first);
      await tester.pumpAndSettle();
      await tester.fling(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -640),
        1200,
      );
      await tester.pumpAndSettle();
      await tester.pageBack();
    });
    binding.reportData = reports;
    debugPrint('FIRSTAID_V2_FRAME_TIMINGS ${jsonEncode(reports)}');
    for (final row in reports.values) {
      expect(row['ui_p95_us'], lessThanOrEqualTo(16667));
      expect(row['raster_p95_us'], lessThanOrEqualTo(16667));
    }
  }, skip: !kProfileMode);
}
