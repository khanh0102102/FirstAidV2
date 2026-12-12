import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/knowledge/domain/lesson_scan.dart';
import 'features/knowledge/data/android_lesson_scanner.dart';
import 'features/first_aid/domain/media.dart';
import 'features/first_aid/data/lesson_media.dart';
import 'core/theme/app_theme.dart';
import 'features/assistant/data/assistant_repository.dart';
import 'features/settings/data/snapshot_repository.dart';
import 'features/home/presentation/mobile_shell.dart';
import 'features/settings/domain/appearance.dart';
import 'features/settings/data/sqlite_appearance.dart';
import 'features/settings/presentation/appearance_cubit.dart';
import 'core/network/app_services.dart';
import 'core/storage/snapshot_store.dart';

class MyApp extends StatelessWidget {
  const MyApp({this.api, this.store, this.appearance, this.scanner, super.key});
  final LessonScanner? scanner;
  final AppearanceRepository? appearance;
  final PublicApi? api;
  final SnapshotStore? store;

  @override
  Widget build(BuildContext context) {
    final client = api ?? PublicApi();
    final db = store ?? SqliteSnapshotStore.instance;
    final home = RepositoryProvider<LessonScanner>.value(
      value: scanner ?? AndroidLessonScanner(),
      child: MobileShell(
        api: RemoteAssistant(client),
        repository: SnapshotRepository(api: client, store: db),
      ),
    );
    return BlocProvider(
      create: (_) => AppearanceCubit(
        appearance ??
            SqliteAppearance(
              db is SqliteSnapshotStore ? db : SqliteSnapshotStore.instance,
            ),
      )..restore(),
      child: RepositoryProvider<LessonMedia>.value(
        value: LessonMediaSource(client, cache: db is ContentCache ? db : null),
        child: BlocBuilder<AppearanceCubit, Appearance>(
          builder: (context, mode) => MaterialApp(
            themeMode: switch (mode) {
              Appearance.system => ThemeMode.system,
              Appearance.light => ThemeMode.light,
              Appearance.dark => ThemeMode.dark,
            },
            darkTheme: AppTheme.darkTheme,
            title: 'FirstAid',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: home,
          ),
        ),
      ),
    );
  }
}
