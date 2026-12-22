-- =============================================================================
-- WDS — 43: text thumbnails for early events
--
-- Fight Night 1–14 and Rising Star 1–5 had no poster, so their cards showed a
-- generic fight photo. Each now gets its own text thumbnail
-- (assets/images/thumbs/<slug>-thumb.jpg, e.g. "WDS FIGHT NIGHT 7").
-- Events that don't exist (e.g. Fight Night 3) are simply skipped.
-- Safe to re-run. Run it once in Supabase -> SQL Editor.
-- =============================================================================

update public.events
   set poster_url = 'assets/images/thumbs/' || slug || '-thumb.jpg'
 where slug in (
   'wds-fight-night-1','wds-fight-night-2','wds-fight-night-3','wds-fight-night-4','wds-fight-night-5',
   'wds-fight-night-6','wds-fight-night-7','wds-fight-night-8','wds-fight-night-9','wds-fight-night-10',
   'wds-fight-night-11','wds-fight-night-12','wds-fight-night-13','wds-fight-night-14',
   'wds-rising-star-1','wds-rising-star-2','wds-rising-star-3','wds-rising-star-4','wds-rising-star-5');

select slug, poster_url from public.events
 where poster_url like 'assets/images/thumbs/%' order by event_date;
