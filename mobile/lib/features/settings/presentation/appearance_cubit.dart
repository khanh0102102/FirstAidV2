import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/appearance.dart';

class AppearanceCubit extends Cubit<Appearance> {
  AppearanceCubit(this.repository) : super(Appearance.system);
  final AppearanceRepository repository;
  bool _changed = false;
  Future<void> _writes = Future.value();
  Future<void> restore() async {
    try {
      final preference = await repository.read();
      if (!isClosed && !_changed) emit(preference);
    } catch (_) {
      // System theme remains usable even when the local disk cannot be opened.
    }
  }

  Future<bool> choose(Appearance preference) async {
    _changed = true;
    emit(preference);
    final write = _writes.then((_) => repository.save(preference));
    _writes = write.catchError((Object _) {});
    try {
      await write;
      return true;
    } catch (_) {
      return false;
    }
  }
}
