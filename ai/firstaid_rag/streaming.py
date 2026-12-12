"""Only phase names leave the worker before the complete, checked result."""
import asyncio
import json
import time
from contextvars import ContextVar
from threading import Event

from fastapi.responses import StreamingResponse

from .models import Response

progress = ContextVar('stream_progress', default=None)


def gemini_stream(client, method, url, *, max_bytes, deadline, **kwargs):
    """Convert bounded provider SSE into one private candidate for normal validation."""
    report = progress.get()
    report('generating')
    url = url.removesuffix(':generateContent') + ':streamGenerateContent?alt=sse'
    size, pending, text, finished = 0, bytearray(), [], False
    with client.stream(method, url, **kwargs) as response:
        response.raise_for_status()
        if not response.headers.get('content-type', '').startswith('text/event-stream'):
            raise ValueError('Invalid event type')
        for chunk in response.iter_bytes():
            report(None)
            size += len(chunk)
            if size > max_bytes or time.monotonic() > deadline:
                raise ValueError('Streaming budget exceeded')
            pending.extend(chunk)
            while b'\n' in pending:
                line, _, pending = pending.partition(b'\n')
                line = line.strip()
                if not line or line.startswith(b':'):
                    continue
                if not line.startswith(b'data:') or finished:
                    raise ValueError('Invalid SSE record')
                event = json.loads(line[5:])
                candidates = event.get('candidates', [])
                if event.get('promptFeedback', {}).get('blockReason') or len(candidates) != 1:
                    raise ValueError('Blocked or missing candidate')
                candidate = candidates[0]
                if candidate.get('finishReason') not in (None, 'STOP'):
                    raise ValueError('Incomplete candidate')
                for part in candidate.get('content', {}).get('parts', []):
                    if not part.get('thought') and part.get('text'):
                        text.append(part['text'])
                        report('receiving')
                finished = candidate.get('finishReason') == 'STOP'
    if pending.strip() or not finished or not text:
        raise ValueError('Truncated stream')
    return {'candidates': [{'finishReason': 'STOP', 'content': {'parts': [{'text': ''.join(text)}]}}]}


def stream_query(engine, query):
    async def events():
        queue = asyncio.Queue()
        stop = Event()
        loop = asyncio.get_running_loop()

        def worker():
            last = None

            def report(stage):
                nonlocal last
                if stop.is_set():
                    raise ValueError('Cancelled')
                if stage and last != stage:
                    last = stage
                    loop.call_soon_threadsafe(queue.put_nowait, {'stage': stage})

            token = progress.set(report)
            try:
                report('retrieving')
                answer = engine.query(query)
            except Exception:
                answer = Response(request_id=query.request_id, status='unavailable')
            finally:
                progress.reset(token)
            if not stop.is_set():
                loop.call_soon_threadsafe(queue.put_nowait, {'result': answer.model_dump(mode='json')})

        job = asyncio.create_task(asyncio.to_thread(worker))
        try:
            async with asyncio.timeout(100):
                while True:
                    event = await queue.get()
                    yield json.dumps(event, ensure_ascii=False) + '\n'
                    if 'result' in event:
                        break
        finally:
            stop.set()
            job.cancel()

    return StreamingResponse(events(), media_type='application/x-ndjson',
                             headers={'X-Accel-Buffering': 'no', 'Cache-Control': 'no-store'})
