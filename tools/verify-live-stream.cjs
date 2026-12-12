// Only an actual grounded response with provider and verification events qualifies.
const assert = require('node:assert/strict');
const {randomUUID} = require('node:crypto');
async function verify() {
  const id=randomUUID();
  const res=await fetch('http://127.0.0.1:8280/api/v1/assistant/query-stream',{
    method:'POST',signal:AbortSignal.timeout(100000),headers:{'Content-Type':'application/json'},
    body:JSON.stringify({client_request_id:id,message:'Tìm hiểu về bỏng',context_mode:'learning'}),
  });
  assert.equal(res.status,200);
  const records=(await res.text()).trim().split('\n').map(line=>JSON.parse(line));
  const result=records.pop().data;
  const stages=records.map(e=>{assert.deepEqual(Object.keys(e),['stage']);return e.stage;});
  assert.deepEqual(stages,['retrieving','generating','receiving','verifying','checking_sources']);
  assert.equal(result.request_id,id);
  assert.equal(result.generation_mode,'grounded');
  assert.equal(result.status,'answered');
  assert.ok(result.citations.length && result.answer_blocks.length);
  console.log(JSON.stringify({time:new Date(),stages,mode:result.generation_mode,citations:result.citations.length}));
}
verify().catch(error=>{console.error('Live Gemini verification failed',error.message);process.exitCode=1;});
