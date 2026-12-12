-- Execute as the owner of a dedicated V2 project before running backend migrations.
-- This role also runs the Node backend. Do not expose firstaid_v2 via the Data API.
BEGIN;
CREATE SCHEMA IF NOT EXISTS firstaid_v2;
REVOKE ALL ON SCHEMA firstaid_v2 FROM PUBLIC, anon, authenticated;
CREATE TABLE IF NOT EXISTS public.firstaid_v2_feed (
  id smallint PRIMARY KEY CHECK (id = 1),
  revision bigint NOT NULL CHECK (revision BETWEEN 1 AND 9007199254740991),
  version text NOT NULL,
  payload jsonb NOT NULL,
  CHECK ((payload->>'schema_version' = '2' AND payload->>'data_version' = version
    AND jsonb_typeof(payload->'articles') = 'array') IS TRUE),
  CHECK (NOT jsonb_path_exists(payload, '$.articles[*] ? (@.status != "PUBLISHED" || @.content_checked != true)'))
);
ALTER TABLE public.firstaid_v2_feed ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.firstaid_v2_feed FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.firstaid_v2_feed TO anon, authenticated;
DROP POLICY IF EXISTS read_published ON public.firstaid_v2_feed;
CREATE POLICY read_published ON public.firstaid_v2_feed FOR SELECT TO anon, authenticated
  USING (id = 1 AND payload->>'data_version' = version);
COMMIT;
