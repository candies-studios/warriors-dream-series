-- =============================================================================
-- WDS — 35: Name spelling — "Mahdi Saremi" -> "Mehdi Saremi"
-- (Fight Night 19 main event vs Gaganpal Singh Dua.)
-- Changes only the fighter's name, so ScoreHUB, the broadcast graphics and the
-- website all show "Mehdi". His profile address stays the same. Safe to re-run.
-- Run it once in Supabase -> SQL Editor.
-- =============================================================================
update public.fighters
   set name = 'Mehdi Saremi'
 where name_key in ('mahdi saremi', 'mehdi saremi')
   and name <> 'Mehdi Saremi';

-- Check
select id, name, country, declared_record, photo_url
  from public.fighters where name_key in ('mahdi saremi', 'mehdi saremi');
