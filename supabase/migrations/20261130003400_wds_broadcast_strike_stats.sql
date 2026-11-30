-- =============================================================================
-- WDS — 34: Strike Sheet numbers for the broadcast graphics
--
-- Lets the broadcast pages (wdsmma.com/broadcast/) read the Strike Sheet
-- counts recorded in ScoreHUB, per bout, round and corner, while a bout is
-- live and after it ends. Read-only: nobody can change stats through it.
-- Only bouts of published (non-draft) events. Cancelled bouts are left out.
--
-- Needs ScoreHUB's Strike Sheet tables (ScoreHUB migrations 002/003) — already
-- in place if the Strike Sheet is in use. Safe to re-run.
-- Run it once in Supabase -> SQL Editor.
-- =============================================================================

create or replace view public.broadcast_bout_stats
with (security_barrier = true) as
select s.bout_id, s.round_number, s.corner,
       s.kd, s.sig_landed, s.sig_attempted, s.total_landed, s.total_attempted,
       s.head_landed, s.body_landed, s.leg_landed,
       s.td_landed, s.td_attempted, s.sub_att, s.ctrl_seconds
  from public.bout_stats s
  join public.bouts  b on b.id = s.bout_id and b.status in ('LIVE', 'COMPLETED')
  join public.events e on e.id = b.event_id and e.status <> 'draft';

comment on view public.broadcast_bout_stats is 'wds:v1 read-only Strike Sheet counts for the broadcast overlay';
grant select on public.broadcast_bout_stats to anon, authenticated;

-- Check: should run without error (0 rows is fine before fight night)
select count(*) as strike_rows_visible from public.broadcast_bout_stats;
