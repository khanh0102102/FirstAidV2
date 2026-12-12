"""Protocol tests only. Live provider acceptance uses tools/verify-live-stream.cjs."""
import json
import httpx
import pytest
from firstaid_rag.generation import GeminiGenerator
from firstaid_rag.streaming import progress
from test_generation import ask


@pytest.mark.parametrize('failure', ['', 'truncated', 'blocked', 'oversize', 'unverified'])
def test_stream_is_private_until_verified(artifact, failure):
    events = []
    calls = []

    def serve(request):
        calls.append(request)
        assert request.headers['x-goog-api-key'] == 'test-only'
        if len(calls) == 2:
            assert request.url.path.endswith(':generateContent')
            return httpx.Response(200, json={'candidates': [{'finishReason':'STOP', 'content': {
                'parts':[{'text':json.dumps({'supported':failure != 'unverified'})}]}}]})
        assert request.url.path.endswith(':streamGenerateContent')
        assert request.url.params['alt'] == 'sse'
        content = json.loads(json.loads(request.content)['contents'][0]['parts'][0]['text'])
        text = content['FOCUS'][2]
        key = next(k for k, v in content['EVIDENCE'].items() if v == text)
        draft = json.dumps({'supported':True,'blocks':[{'kind':'paragraph','text':text,'evidence_ids':[key]}]})
        chunks = [{'content':{'parts':[{'text':draft[:10]}]}},
                  {'content':{'parts':[{'text':draft[10:]}]},'finishReason':'STOP'}]
        if failure == 'truncated':
            chunks.pop()
        if failure == 'blocked':
            chunks[-1]['finishReason'] = 'SAFETY'
        if failure == 'oversize':
            chunks[0]['content']['parts'][0]['text'] = 'X' * 300000
        lines = ''.join('data: ' + json.dumps({'candidates':[c]}) + '\n\n' for c in chunks)
        return httpx.Response(200, headers={'Content-Type':'text/event-stream'}, content=lines)

    token = progress.set(lambda stage: events.append(stage) if stage else None)
    try:
        result = ask(artifact, GeminiGenerator('test-model','test-only',transport=httpx.MockTransport(serve)))
    finally:
        progress.reset(token)
    assert set(events) <= {'generating','receiving','verifying'}
    assert result.generation_mode == ('extractive' if failure else 'grounded')
    if not failure:
        assert events[0] == 'generating' and events[-1] == 'verifying'
        assert events.count('receiving') == 2 and len(calls) == 2
