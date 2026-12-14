-- =============================================================================
-- WDS — 40: Fight Night 19 — show "Championship Series" on its event cards
--
-- The event cards (home page and Events page) showed "Warriors Dream Series"
-- above the title. Fight Night 19 is a Championship Series event, like every
-- other Fight Night. Safe to re-run. Run it once in Supabase -> SQL Editor.
-- =============================================================================

update public.events
   set series = 'championship', series_label = 'Championship Series'
 where slug = 'wds-fight-night-19';

select slug, series, series_label from public.events where slug = 'wds-fight-night-19';
