const { snapshot } = require('./snapshot.service');

// Called on the SAME connection, before the editorial transaction commits.
// Lock the singleton before building the projection, including the initial seed.
async function refreshFeed(db, config) {
  if (!config.supabaseSync) return;
  const schema = (await db.query('SELECT current_schema() AS name')).rows[0].name;
  if (schema !== 'firstaid_v2') throw Error('Expected private V2 schema');
  await db.query('SELECT id FROM public_data_state WHERE id=1 FOR UPDATE');
  const previous = (await db.query('SELECT version FROM public.firstaid_v2_feed WHERE id=1')).rows[0];
  const { payload } = await snapshot(db, config, {schema_version:'2'}, previous && '"' + previous.version + '"');
  if (!payload) return;
  if (payload.articles.some(a => !a.content_checked || a.status !== 'PUBLISHED' || !a.checked_at)) {
    throw Error('Unreviewed content');
  }
  await db.query(`INSERT INTO public.firstaid_v2_feed AS feed(id,revision,version,payload)
    VALUES(1,1,$1,$2::jsonb) ON CONFLICT(id) DO UPDATE
    SET revision=feed.revision+1,version=excluded.version,payload=excluded.payload
    WHERE feed.version<>excluded.version`, [payload.data_version, JSON.stringify(payload)]);
}

module.exports = { refreshFeed };
