-- =============================================================================
-- WDS — 38: Photos for Anna Safeeva and Kishor Begur Kumar (Fight Night 19)
-- Only sets their profile photos. Safe to re-run.
-- Run it once in Supabase -> SQL Editor.
-- =============================================================================
update public.fighters set photo_url = 'https://wdsmma.com/assets/images/fight-night-19/anna-safeeva.webp'
 where name_key = 'anna safeeva';
update public.fighters set photo_url = 'https://wdsmma.com/assets/images/fight-night-19/kishor-begur-kumar.webp'
 where name_key = 'kishor begur kumar';

-- Check
select name, photo_url from public.fighters where name_key in ('anna safeeva', 'kishor begur kumar');
