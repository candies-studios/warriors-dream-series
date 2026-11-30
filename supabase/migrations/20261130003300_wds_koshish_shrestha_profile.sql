-- =============================================================================
-- WDS — 33: Koshish Shrestha profile (Fight Night 19, bout 2 vs Nitesh Binha)
--   Photo, country Nepal, height 175 cm (5'9"), pro record 3-0-0.
-- Only changes his fighter profile. Safe to re-run.
-- (The photos of Shalinee Solanki, Abhishek and Aryan Adhana were edited on the
--  website with the same file names, so nothing needs changing for them here.)
-- Run it once in Supabase -> SQL Editor.
-- =============================================================================
update public.fighters
   set photo_url       = 'https://wdsmma.com/assets/images/fight-night-19/koshish-shrestha.webp',
       country         = 'Nepal',
       height          = '175 cm',
       declared_record = '3-0-0'
 where name_key = 'koshish shrestha';

-- Check
select name, country, height, declared_record, photo_url
  from public.fighters where name_key = 'koshish shrestha';
