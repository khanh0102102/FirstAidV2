import 'dart:typed_data';
import '../../first_aid/domain/search.dart';

enum ChatStatus {
  answered,
  clarificationNeeded,
  emergencyRedirect,
  insufficientEvidence,
  outOfScope,
  unavailable,
}

class ChatCitation {
  ChatCitation(this.json);
  final Map<String, dynamic> json;
  String get id => json['id'] as String;
  String get sourceId => json['source_id'] as String;
  int get revision => json['source_revision'] as int;
}

class ChatReply {
  ChatReply({
    required this.status,
    this.blocks = const [],
    this.citations = const [],
    this.question,
    this.categoryCode,
    this.articleId,
    this.blockKinds = const [],
  });
  final ChatStatus status;
  final List<String> blocks;
  final List<String> blockKinds;
  final List<ChatCitation> citations;
  final String? question, categoryCode, articleId;
}

class ChatTurn {
  const ChatTurn(
    this.message,
    this.age, {
    this.reply,
    this.offline = false,
    this.hasImage = false,
    this.issue,
  });
  final String message;
  final String? age;
  final ChatReply? reply;
  final bool offline, hasImage;
  final String? issue;
}

class LearningAttachment {
  const LearningAttachment(this.bytes, this.mime);
  final Uint8List bytes;
  final String mime;
}

Uri? sourceUri(Map<String, dynamic> source) {
  final uri = Uri.tryParse(source['original_url'] as String? ?? '');
  return uri != null &&
          {'http', 'https'}.contains(uri.scheme) &&
          uri.host.isNotEmpty &&
          uri.userInfo.isEmpty
      ? uri
      : null;
}

class StaleCitation implements Exception {}

class ChatFailure implements Exception {
  const ChatFailure({this.offline = false, this.status});
  final bool offline;
  final int? status;
}

class Question {
  const Question(this.message, this.age, this.history, this.attachment);
  final String message;
  final String? age;
  final List<String> history;
  final LearningAttachment? attachment;
}

abstract interface class AssistantRepository {
  Future<bool> online();
  void cancel();
  Future<ChatReply> ask(Question question, void Function(String) progress);
  Future<Map<String, dynamic>> verify(ChatCitation citation, String? age);
  Future<LearningAttachment?> pick();
  Future<void> discardLostImages();
}

class AskAssistant {
  const AskAssistant(this.repository);
  final AssistantRepository repository;
  Question prepare(
    String message,
    String? age,
    List<ChatTurn> previous,
    LearningAttachment? image,
  ) {
    if (message.isEmpty || message.length > 2000) throw const ChatFailure();
    final normalized = searchKey(message);
    final ages = RegExp(r'\b(\d{1,3}) tuoi\b').allMatches(normalized).toList();
    if (RegExp(r'\b(tre|be)\b').hasMatch(normalized) &&
        !normalized.contains('nguoi lon')) {
      age = 'CHILD';
    } else if (normalized.contains('nguoi lon') &&
        !normalized.contains('tre em')) {
      age = 'ADULT';
    } else {
      age ??= ages.length == 1
          ? (int.parse(ages.single.group(1)!) >= 18 ? 'ADULT' : 'CHILD')
          : previous.isEmpty
          ? null
          : previous.last.age;
    }
    final context = previous
        .where(
          (turn) =>
              turn.reply?.status == ChatStatus.answered ||
              turn.reply?.status == ChatStatus.clarificationNeeded,
        )
        .map((turn) {
          final code = turn.reply?.categoryCode;
          if (turn.hasImage &&
              code != null &&
              RegExp(r'^FA\d{2}$').hasMatch(code)) {
            final index = int.parse(code.substring(2)) - 1;
            if (index >= 0 &&
                index < situations.length &&
                turn.message.length < 1900) {
              return '${situations[index]} · ${turn.message}';
            }
          }
          return turn.message;
        })
        .toList();

    return Question(
      message,
      age,
      context.skip(context.length > 4 ? context.length - 4 : 0).toList(),
      image,
    );
  }

  Future<ChatReply> call(Question question, void Function(String) progress) =>
      repository.ask(question, progress);
}
