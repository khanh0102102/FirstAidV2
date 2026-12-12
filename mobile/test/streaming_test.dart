import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/network/app_services.dart';
import 'package:mobile/features/assistant/data/assistant_repository.dart';
import 'package:mobile/features/assistant/presentation/assistant_cubit.dart';
import 'support/mobile_fakes.dart';

void main() {
  test('Mobile accepts status codes and exactly one final record', () async {
    final events = <String>[];
    final bytes = utf8.encode('{"stage":"receiving"}\n{"data":{"id":"đủ"}}\n');
    final result = await PublicApi.parseEvents(
      Stream.fromIterable(bytes.map((b) => [b])),
      events.add,
    );
    expect(result['id'], 'đủ');
    expect(events, ['receiving']);
    for (final line in [
      '{"stage":"receiving"}',
      '{"stage":"untrusted text"}',
      '{"data":{}}\n{"data":{}}',
      '{"text":"private draft"}',
    ]) {
      await expectLater(
        PublicApi.parseEvents(Stream.value(utf8.encode(line)), events.add),
        throwsFormatException,
      );
    }
  });

  test(
    'Cancel ignores a late answer without corrupting the next conversation',
    () async {
      final api = FakeApi();
      final pending = Completer<Map<String, dynamic>>();
      api.onAsk = (_) => pending.future;
      final cubit = AssistantCubit(RemoteAssistant(api));
      addTearDown(cubit.close);
      final task = cubit.send('Kiến thức', null);
      cubit.cancel();
      expect(cubit.state.sending, isFalse);
      pending.complete({
        'request_id': api.requests.first['client_request_id'],
        'status': 'unavailable',
      });
      await task;
      expect(cubit.state.turns, isEmpty);
    },
  );
}
