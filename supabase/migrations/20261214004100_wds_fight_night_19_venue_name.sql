-- =============================================================================
-- WDS — 41: Fight Night 19 — venue name
--
-- "CIDCO Exhibition Ground" -> "CIDCO Exhibition & Convention Centre"
-- (city stays "Vashi, Navi Mumbai"). Shown on the event cards of the home page,
-- the Events page and in ScoreHUB. Safe to re-run.
-- Run it once in Supabase -> SQL Editor.
-- =============================================================================

update public.events
   set venue = 'CIDCO Exhibition & Convention Centre', card_updated_at = now()
 where slug = 'wds-fight-night-19';

select slug, venue, city from public.events where slug = 'wds-fight-night-19';
