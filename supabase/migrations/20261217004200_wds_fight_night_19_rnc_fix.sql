-- =============================================================================
-- WDS — 42: Fight Night 19 — fix two submission results
--
-- Shoaib Khan vs Ibrokhim Shoimov and Adnan Deshmukh vs Pratik Shetty ended by
-- rear-naked choke (a submission). Migration 39 saved them with the code "RNC",
-- which in ScoreHUB means "Verbal submission". This sets them to SUBMISSION.
-- Winners, rounds and times stay the same. Safe to re-run.
-- Run it once in Supabase -> SQL Editor.
-- =============================================================================

update public.bouts b
   set result_type = 'SUBMISSION',
       result_note = 'Submission (rear-naked choke). Official WDS Fight Night 19 results sheet.'
  from public.events e
 where e.id = b.event_id
   and e.slug = 'wds-fight-night-19'
   and b.result_type = 'RNC';

select b.bout_number as "#", fb.name as blue, fr.name as red, b.result_type, b.result_note
  from public.bouts b
  join public.events e    on e.id = b.event_id
  join public.fighters fb on fb.id = b.blue_fighter_id
  join public.fighters fr on fr.id = b.red_fighter_id
 where e.slug = 'wds-fight-night-19' and b.result_type = 'SUBMISSION'
 order by b.bout_number desc;
