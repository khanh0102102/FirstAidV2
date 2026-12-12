import '../../../core/storage/snapshot_store.dart';
import '../domain/appearance.dart';

class SqliteAppearance implements AppearanceRepository {
  const SqliteAppearance(this.db);
  final SqliteSnapshotStore db;
  @override
  Future<Appearance> read() async {
    final value = await db.preference('appearance');
    return Appearance.values.firstWhere(
      (item) => item.name == value,
      orElse: () => Appearance.system,
    );
  }

  @override
  Future<void> save(Appearance preference) =>
      db.setPreference('appearance', preference.name);
}
