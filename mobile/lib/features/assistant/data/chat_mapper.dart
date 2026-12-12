import '../domain/assistant.dart';

abstract final class ChatMapper {
  static ChatReply parse(Map<String, dynamic> data, String requestId) {
    if (data['request_id'] != requestId) {
      throw const FormatException('Mismatched request');
    }
    final status = switch (data['status']) {
      'answered' => ChatStatus.answered,
      'clarification_needed' => ChatStatus.clarificationNeeded,
      'emergency_redirect' => ChatStatus.emergencyRedirect,
      'insufficient_evidence' => ChatStatus.insufficientEvidence,
      'out_of_scope' => ChatStatus.outOfScope,
      'unavailable' => ChatStatus.unavailable,
      _ => throw const FormatException('Unknown chat status'),
    };
    final blocks = <String>[], kinds = <String>[], citations = <ChatCitation>[];
    if (status == ChatStatus.answered) {
      final byId = <String, ChatCitation>{};
      for (final raw in data['citations'] as List) {
        final citation = ChatCitation(Map<String, dynamic>.from(raw as Map));
        if (citation.id.isEmpty ||
            citation.sourceId.isEmpty ||
            citation.revision < 1 ||
            byId.containsKey(citation.id) ||
            (citation.json['evidence_id'] as String? ?? '').isEmpty) {
          throw const FormatException('Invalid citation');
        }
        byId[citation.id] = citation;
      }
      for (final raw in data['answer_blocks'] as List) {
        final text = (raw['text'] as String).trim();
        final ids = List<String>.from(raw['citation_ids'] as List);
        if (text.isEmpty ||
            ids.isEmpty ||
            ids.any((id) => !byId.containsKey(id))) {
          throw const FormatException('Uncited answer');
        }
        blocks.add(text);
        final kind =
            raw['kind'] as String? ??
            (blocks.length == 1 ? 'heading' : 'paragraph');
        if (!{
          'paragraph',
          'heading',
          'steps',
          'warning',
          'help',
        }.contains(kind)) {
          throw const FormatException('Unknown answer block kind');
        }
        kinds.add(kind);
        for (final id in ids) {
          if (!citations.contains(byId[id])) citations.add(byId[id]!);
        }
      }
      if (blocks.isEmpty) throw const FormatException('Empty answer');
    }
    final question = data['clarification_question'] as String?;
    if (status == ChatStatus.clarificationNeeded &&
        (question == null || question.trim().isEmpty)) {
      throw const FormatException('Missing clarification');
    }
    return ChatReply(
      status: status,
      blocks: blocks,
      blockKinds: kinds,
      citations: citations,
      question: question,
      categoryCode: data['suggested_category_code'] as String?,
      articleId: data['suggested_article_id'] as String?,
    );
  }
}
