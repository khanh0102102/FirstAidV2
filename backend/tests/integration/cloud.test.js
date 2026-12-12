const { test } = require('node:test');
const assert = require('node:assert/strict');
const { readFile } = require('node:fs/promises');
const { randomUUID } = require('node:crypto');
const { fixture } = require('../helpers/integration');
const { refreshFeed } = require('../../src/modules/snapshot/cloud');
const { Articles } = require('../../src/modules/articles/article.service');

test('Supabase projection, withdrawal, rollback and RLS on disposable PostgreSQL', async t => {
  const f=await fixture(t);
  const db=await f.pool.connect();
  try {
    await db.query('BEGIN');
    const original=(await db.query('SELECT current_schema() AS name')).rows[0].name;
    assert.match(original,/^firstaid_test_[a-f0-9]+$/);
    assert.equal((await db.query("SELECT to_regclass('public.firstaid_v2_feed') AS table_name")).rows[0].table_name,null);
    const role='reader_'+randomUUID().replaceAll('-','');
    await db.query('CREATE ROLE '+role+' NOLOGIN');
    await db.query('ALTER SCHEMA "' + original + '" RENAME TO firstaid_v2');
    await db.query('SET LOCAL search_path=firstaid_v2');
    const ddl=await readFile('db/supabase.sql','utf8');
    await db.query(ddl.replace('BEGIN;','').replace('COMMIT;','').replaceAll('anon, authenticated',role));
    const config={...f.config,supabaseSync:true};
    await refreshFeed(db,config);
    const feed=async()=> (await db.query('SELECT * FROM public.firstaid_v2_feed')).rows[0];
    const first=await feed();
    assert.equal(first.payload.articles.length,24);
    assert.ok(first.payload.articles.every(a=>a.content_checked && a.status==='PUBLISHED'));
    await refreshFeed(db,config);
    assert.equal((await feed()).revision,first.revision);
    await db.query('SAVEPOINT prior');
    const item=first.payload.articles[0];
    await new Articles(db,config).unpublish(item.id,item.content_revision);
    await refreshFeed(db,config);
    assert.equal((await feed()).revision,first.revision+1);
    assert.ok(!(await feed()).payload.articles.some(a=>a.id===item.id));
    await db.query('ROLLBACK TO prior');
    await db.query('SET LOCAL ROLE '+role);
    assert.equal((await feed()).version,first.version);
    assert.equal((await db.query("SELECT has_schema_privilege(current_user,'firstaid_v2','USAGE') AS allowed")).rows[0].allowed,false);
    await assert.rejects(db.query('DELETE FROM public.firstaid_v2_feed'),{code:'42501'});
  } finally {
    await db.query('ROLLBACK');
    db.release();
  }
});
