import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/core/storage/snapshot_store.dart';
import 'package:mobile/features/settings/data/sqlite_appearance.dart';
import 'package:mobile/features/settings/domain/appearance.dart';
import 'package:mobile/features/settings/presentation/appearance_cubit.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'support/mobile_fakes.dart';

class Preference implements AppearanceRepository {
  Appearance value = Appearance.system;
  @override
  Future<Appearance> read() async => value;
  @override
  Future<void> save(Appearance preference) async {
    value = preference;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('Theme selection persists in SQLite after a full close', () async {
    final dir = await Directory.systemTemp.createTemp('v2-theme');
    final db = SqliteSnapshotStore(
      factory: databaseFactoryFfi,
      path: '${dir.path}/theme.db',
    );
    addTearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });
    for (final mode in Appearance.values) {
      final first = AppearanceCubit(SqliteAppearance(db));
      expect(await first.choose(mode), true);
      await first.close();
      await db.close();
      final next = AppearanceCubit(SqliteAppearance(db));
      await next.restore();
      expect(next.state, mode);
      await next.close();
    }
  });
  testWidgets(
    'Follow system, visit the dark tabs, switch to light and return to system',
    (tester) async {
      final store = Preference();
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(
        MyApp(appearance: store, api: FakeApi(), store: MemoryStore()),
      );
      await tester.pumpAndSettle();
      for (final label in ['Kiến thức', 'Hỏi đáp', 'Trang chủ']) {
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.byType(Scaffold).last)).brightness,
          Brightness.dark,
        );
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.byTooltip('Cài đặt và dữ liệu'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Sáng'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      for (final entry in [
        ('Sáng', Appearance.light),
        ('Tối', Appearance.dark),
        ('Hệ thống', Appearance.system),
      ]) {
        await Scrollable.ensureVisible(
          tester.element(find.text(entry.$1)),
          alignment: .5,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(entry.$1));
        await tester.pumpAndSettle();
        expect(store.value, entry.$2);
        expect(
          Theme.of(tester.element(find.text(entry.$1))).brightness,
          entry.$2 == Appearance.light ? Brightness.light : Brightness.dark,
        );
      }
    },
  );
}
