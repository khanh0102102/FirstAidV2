import 'package:flutter_bloc/flutter_bloc.dart';
import '../../first_aid/domain/library.dart';
import '../domain/content.dart';

enum UpdateStatus { idle, loading, updating, unchanged, success, failed }

class ContentState {
  const ContentState({
    this.library,
    this.version,
    this.generatedAt,
    this.downloadedAt,
    this.status = UpdateStatus.loading,
    this.message,
  });
  final ReferenceLibrary? library;
  final String? version, generatedAt, downloadedAt, message;
  final UpdateStatus status;
  factory ContentState.of(
    Catalogue data,
    UpdateStatus status, {
    String? message,
  }) => ContentState(
    library: data.library,
    version: data.version,
    generatedAt: data.generatedAt,
    downloadedAt: data.downloadedAt,
    status: status,
    message: message,
  );
}

class ContentUpdateCubit extends Cubit<ContentState> {
  ContentUpdateCubit(ContentRepository repository)
    : _load = LoadContent(repository),
      _sync = SyncContent(repository),
      super(const ContentState());
  final LoadContent _load;
  final SyncContent _sync;
  Catalogue? _current;
  bool _busy = false;
  Future<void> load() async {
    if (_busy || isClosed) return;
    _busy = true;
    try {
      final data = await _load();
      _current = data;
      if (!isClosed) emit(ContentState.of(data, UpdateStatus.idle));
    } catch (_) {
      if (!isClosed) {
        emit(
          const ContentState(
            status: UpdateStatus.failed,
            message: 'Không tải được dữ liệu trên thiết bị. Hãy thử lại.',
          ),
        );
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> update() async {
    final before = _current;
    if (_busy || before == null || isClosed) return;
    _busy = true;
    emit(ContentState.of(before, UpdateStatus.updating));
    try {
      final changed = await _sync(before);
      if (isClosed) return;
      _current = changed ?? before;
      emit(
        ContentState.of(
          _current!,
          changed == null ? UpdateStatus.unchanged : UpdateStatus.success,
        ),
      );
    } catch (error) {
      if (!isClosed) {
        emit(
          ContentState.of(
            before,
            UpdateStatus.failed,
            message: error is FormatException
                ? 'Bản dữ liệu chưa tương thích. Cập nhật ứng dụng hoặc thử lại sau. Nội dung hiện tại vẫn được giữ.'
                : 'Chưa thể cập nhật. Kiểm tra kết nối và thử lại. Nội dung hiện tại vẫn được giữ.',
          ),
        );
      }
    } finally {
      _busy = false;
    }
  }
}
