enum Appearance { system, light, dark }

abstract interface class AppearanceRepository {
  Future<Appearance> read();
  Future<void> save(Appearance preference);
}
