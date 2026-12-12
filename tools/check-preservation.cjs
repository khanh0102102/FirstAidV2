// Run from the V2 root after starting its local stack.
const fs = require('node:fs');
const crypto = require('node:crypto');
const assert = require('node:assert/strict');
const hashes = require('../docs/capstone/evidence/content-sha256.json');
const files = Object.keys(hashes).filter(file=>/^(mobile\/assets\/|contracts\/|backend\/db\/migrations\/|artwork\/)/.test(file));
for (const file of files) {
  const bytes = fs.readFileSync(file);
  const content = /\.(json|md|txt|sql|svg|yaml|yml|csv)$/i.test(file) ? bytes.toString('utf8').replace(/\r\n/g,'\n') : bytes;
  assert.equal(crypto.createHash('sha256').update(content).digest('hex'),hashes[file],file);
}
const base = 'http://127.0.0.1:8280/api/v1';
const bundle = require('../mobile/assets/content/offline_snapshot.json');
async function main() {
  const report = {unchangedFiles:files.length,versions:[]};
  for (const query of ['region_code=VN-DN','schema_version=2']) {
    const url = base + '/offline-snapshot?' + query;
    const response = await fetch(url);
    assert.equal(response.status,200);
    const {data} = await response.json();
    const etag = response.headers.get('etag');
    assert.equal(etag,'"'+data.data_version+'"');
    assert.equal((await fetch(url,{headers:{'If-None-Match':etag}})).status,304);
    for (const field of ['categories','articles','sources']) {
      assert.deepEqual(data[field].map(row=>row.id).sort(),bundle[field].map(row=>row.id).sort());
    }
    for (const article of data.articles) {
      const expected=bundle.articles.find(row=>row.id===article.id);
      for (const field of ['title','summary','recognition','quick_actions','warnings','seek_help','age_group','applies_to']) {
        assert.deepEqual(article[field],expected[field],article.id+' '+field);
      }
      assert.equal(article.steps.length,expected.steps.length);
      for (const [i,step] of article.steps.entries()) {
        for(const field of ['position','title','instruction','asset_key','alt_text']) assert.equal(step[field],expected.steps[i][field]);
      }
      assert.ok(article.content_checked && article.status==='PUBLISHED' && article.references.length);
      assert.deepEqual(article.references.map(r=>r.source_id).sort(),expected.references.map(r=>r.source_id).sort());
    }
    report.versions.push({schema:data.schema_version,articles:data.articles.length,categories:data.categories.length,
      sources:data.sources.length,steps:data.articles.reduce((n,a)=>n+a.steps.length,0),etag304:true});
  }
  const response=await fetch(base+'/assistant/query-stream',{method:'POST',headers:{'Content-Type':'application/json'},
    body:JSON.stringify({client_request_id:crypto.randomUUID(),message:'Kiến thức sơ cứu bỏng nhiệt nhẹ',context_mode:'learning'})});
  const records=(await response.text()).trim().split('\n').map(line=>JSON.parse(line));
  const result=records.pop().data;
  assert.equal(result.status,'answered');
  assert.ok(result.citations.length);
  report.chat={stages:records.map(row=>row.stage),mode:result.generation_mode,citations:result.citations.length};
  console.log(JSON.stringify(report,null,2));
}
main().catch(error=>{console.error(error.message);process.exitCode=1;});
