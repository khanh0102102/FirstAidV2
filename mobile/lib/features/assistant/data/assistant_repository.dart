import 'dart:math';
import 'package:dio/dio.dart';
import '../../../core/network/app_services.dart';
import '../domain/assistant.dart';
import 'chat_mapper.dart';
import 'citation_service.dart';
import 'learning_image_picker.dart';

class RemoteAssistant implements AssistantRepository {
  RemoteAssistant(this.api, {LearningImagePicker? picker})
    : _picker = picker ?? LearningImagePicker();
  final PublicApi api;
  final LearningImagePicker _picker;
  @override
  Future<bool> online() => api.network.isOnline();
  @override
  Future<LearningAttachment?> pick() => _picker.pick();
  @override
  Future<void> discardLostImages() => _picker.discardLostImages();
  @override
  Future<Map<String, dynamic>> verify(
    ChatCitation citation,
    String? age,
  ) async {
    try {
      return await verifyCitation(api, citation, age);
    } on DioException catch (error) {
      if ({404, 410}.contains(error.response?.statusCode)) {
        throw StaleCitation();
      }
      throw const ChatFailure();
    }
  }

  String _requestId() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  CancelToken? _pending;
  @override
  void cancel() => _pending?.cancel();
  @override
  Future<ChatReply> ask(
    Question question,
    void Function(String) progress,
  ) async {
    final token = CancelToken();
    _pending = token;
    final id = _requestId();
    final request = <String, dynamic>{
      'client_request_id': id,
      'message': question.message,
      'age_group': question.age,
      'context_mode': 'learning',
      if (question.history.isNotEmpty) 'context_messages': question.history,
    };
    final image = question.attachment;
    try {
      final operation = image == null
          ? api.askStream(request, token, progress)
          : api.askImage(request, image.bytes, image.mime, cancelToken: token);
      final result = await operation.timeout(
        const Duration(seconds: AppEnvironment.chatTimeoutSeconds),
        onTimeout: () {
          token.cancel();
          throw const ChatFailure();
        },
      );
      return ChatMapper.parse(result, id);
    } on OfflineException {
      throw const ChatFailure(offline: true);
    } on DioException catch (error) {
      throw ChatFailure(status: error.response?.statusCode);
    } finally {
      if (identical(_pending, token)) _pending = null;
    }
  }
}
