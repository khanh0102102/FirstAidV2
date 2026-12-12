import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/assistant.dart';
export '../domain/assistant.dart';

class AssistantState {
  const AssistantState({
    this.turns = const [],
    this.sending = false,
    this.stage,
    this.offline = false,
  });
  final List<ChatTurn> turns;
  final bool sending, offline;
  final String? stage;
}

class AssistantCubit extends Cubit<AssistantState> {
  AssistantCubit(this.api) : super(const AssistantState());
  final AssistantRepository api;
  late final ask = AskAssistant(api);
  int _generation = 0;
  void cancel() {
    if (!state.sending) return;
    _generation++;
    api.cancel();
    emit(
      AssistantState(
        turns: state.turns.take(state.turns.length - 1).toList(),
        offline: state.offline,
      ),
    );
  }

  @override
  Future<void> close() {
    _generation++;
    api.cancel();
    return super.close();
  }

  void clearConversation() {
    if (!state.sending) emit(AssistantState(offline: state.offline));
  }

  Future<void> checkConnection() async {
    final online = await api.online();
    if (!isClosed) {
      emit(
        AssistantState(
          turns: state.turns,
          sending: state.sending,
          offline: !online,
        ),
      );
    }
  }

  Future<void> send(
    String message,
    String? age, {
    bool retry = false,
    Uint8List? image,
    String? mime,
  }) async {
    message = message.trim();
    if (state.sending || message.isEmpty || message.length > 2000) return;
    final attempt = ++_generation;
    final previous = [...state.turns];
    if (retry && previous.isNotEmpty) previous.removeLast();
    final question = ask.prepare(
      message,
      age,
      previous,
      image == null ? null : LearningAttachment(image, mime!),
    );
    age = question.age;
    emit(
      AssistantState(
        turns: [
          ...previous,
          ChatTurn(message, age, hasImage: image != null),
        ],
        sending: true,
      ),
    );
    ChatReply reply;
    String? issue;
    var offline = false;
    try {
      reply = await ask(question, (stage) {
        if (!isClosed && attempt == _generation && state.stage != stage) {
          emit(AssistantState(turns: state.turns, sending: true, stage: stage));
        }
      });
    } catch (error) {
      offline = error is ChatFailure && error.offline;
      if (image != null && error is ChatFailure) {
        issue = switch (error.status) {
          403 =>
            'Máy chủ chưa cho phép gửi ảnh. Bạn có thể tiếp tục bằng câu hỏi văn bản.',
          404 || 405 =>
            'Máy chủ chưa hỗ trợ nhận ảnh. Bạn có thể mô tả hình bằng chữ để tiếp tục.',
          413 => 'Ảnh quá lớn. Hãy chọn ảnh dưới 5 MiB và 16 triệu điểm ảnh.',
          415 => 'Máy chủ chỉ nhận ảnh JPEG hoặc PNG hợp lệ.',
          _ => null,
        };
      }
      reply = ChatReply(status: ChatStatus.unavailable);
    }
    if (!isClosed && attempt == _generation) {
      emit(
        AssistantState(
          turns: [
            ...previous,
            ChatTurn(
              message,
              age,
              reply: reply,
              offline: offline,
              hasImage: image != null,
              issue: issue,
            ),
          ],
          offline: offline,
        ),
      );
    }
  }
}
