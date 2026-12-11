-- =============================================================================
-- WDS — 37: Fight Night 19 — card update from the official sheet (11 Dec 2026)
--
--   15 MAIN EVENT  Gaganpal Singh Dua    vs Mehdi Saremi               Light Heavyweight 93.0 kg
--   14 CO-MAIN     Shoaib Khan           vs Ibrokhim Shoimov           Flyweight 56.7 kg       (now the co-main)
--   13             Bishal Sahu           vs Kishor Begur Kumar         Flyweight 56.7 kg       (NEW opponent, replaces Jake Bron)
--   12             Raj Singh Baghel      vs Dzhavkharali Nuraliev      Bantamweight 61.2 kg
--   11             Ashish Rawat          vs Safarov Yoqubjon           Flyweight 56.7 kg
--   10             Nitesh Binha          vs Koshish Shrestha           Lightweight 70.3 kg
--    9             Alena Ignateva        vs Queenie Mae Paguio         Catchweight 50 kg
--    8             Adnan Deshmukh        vs Pratik Shetty              Welterweight 77.1 kg
--    7             Sangramsingh Godase   vs Siddiqui Altamash Shahanawaz  Flyweight 56.7 kg
--    6             Kimson Tony           vs Sohail Khan                Welterweight 77.1 kg
--    5             Chhabi (Kapil) Gupta  vs Shaheen Commando           Featherweight 65.8 kg
--    4             Thiaumuanlal Guite    vs Sachin Singh               Flyweight 56.7 kg
--    3             Rohit Raina           vs Ajay Sharma                Bantamweight 61.2 kg
--    2             Abhishek              vs Aryan Adhana               Catchweight 80 kg
--    1  K1 BOUT    Anna Safeeva          vs Shalinee Solanki           K1 Catchweight 55 kg    (NEW; "Shalini Singh" on the sheet)
--
-- Removed: Surbala Laishram vs Shalinee Solanki (was the co-main) — the bout is
-- deleted, together with any officials assigned to it. Shalinee keeps her
-- profile and moves to the K1 bout.
-- Bouts are matched by their fighters. Officials on the other bouts stay.
-- Stops without changing anything if a Fight Night 19 bout has started or has
-- scores. Safe to re-run.
-- Run it once in Supabase -> SQL Editor.
-- =============================================================================

do $$
declare
  ev record; blocked int; r record; bid uuid;
  sur uuid; sha uuid; jake uuid; kis uuid; anna uuid; bis uuid; sho uuid;
begin
  select id, event_date into ev from public.events where slug = 'wds-fight-night-19';
  if ev.id is null then raise exception 'Event wds-fight-night-19 not found'; end if;

  select count(*) into blocked from public.bouts b
   where b.event_id = ev.id
     and (b.status in ('LIVE','COMPLETED') or exists (select 1 from public.round_scores s where s.bout_id = b.id));
  if blocked > 0 then
    raise exception 'Fight Night 19 already has % bout(s) started or scored — nothing changed.', blocked;
  end if;

  select id into sur  from public.fighters where name_key in ('surbala devi laishram','surbala laishram') order by created_at limit 1;
  select id into sha  from public.fighters where name_key in ('shalinee solanki','shalini singh') order by created_at limit 1;
  select id into jake from public.fighters where name_key = 'jake bron' order by created_at limit 1;
  select id into bis  from public.fighters where name_key = 'bishal sahu' order by created_at limit 1;
  select id into sho  from public.fighters where name_key = 'shoaib khan' order by created_at limit 1;
  if sha is null or bis is null or sho is null then raise exception 'Shalinee Solanki, Bishal Sahu or Shoaib Khan not found — nothing changed.'; end if;

  -- new fighters (re-used if they already exist)
  select id into kis from public.fighters where name_key = 'kishor begur kumar' order by created_at limit 1;
  if kis is null then insert into public.fighters (name, weight_class) values ('Kishor Begur Kumar', 'Flyweight') returning id into kis; end if;
  select id into anna from public.fighters where name_key = 'anna safeeva' order by created_at limit 1;
  if anna is null then insert into public.fighters (name, weight_class) values ('Anna Safeeva', 'Catchweight') returning id into anna; end if;

  -- 1. remove Surbala Laishram vs Shalinee Solanki
  if sur is not null then
    delete from public.bouts
     where event_id = ev.id and sur in (blue_fighter_id, red_fighter_id) and sha in (blue_fighter_id, red_fighter_id);
    delete from public.event_fighters ef
     where ef.event_id = ev.id and ef.fighter_id = sur
       and not exists (select 1 from public.bouts b where b.event_id = ev.id and sur in (b.blue_fighter_id, b.red_fighter_id));
  end if;

  -- 2. Bishal Sahu's opponent: Jake Bron -> Kishor Begur Kumar
  if jake is not null then
    update public.bouts set red_fighter_id  = kis where event_id = ev.id and blue_fighter_id = bis and red_fighter_id  = jake;
    update public.bouts set blue_fighter_id = kis where event_id = ev.id and red_fighter_id  = bis and blue_fighter_id = jake;
    delete from public.event_fighters ef
     where ef.event_id = ev.id and ef.fighter_id = jake
       and not exists (select 1 from public.bouts b where b.event_id = ev.id and jake in (b.blue_fighter_id, b.red_fighter_id));
  end if;

  -- 3. new K1 bout: Anna Safeeva vs Shalinee Solanki (3 x 3 min, like earlier WDS K1 bouts)
  if not exists (select 1 from public.bouts where event_id = ev.id and anna in (blue_fighter_id, red_fighter_id)) then
    insert into public.bouts
      (event_id, bout_number, bout_name, bout_type, discipline, weight_class, bout_date,
       total_rounds, round_duration, current_round, status, blue_fighter_id, red_fighter_id)
    values
      (ev.id, 99, 'K1 · Catchweight · 55 kg', 'AMATEUR', 'K1', 'Catchweight', ev.event_date, 3, 180, 0, 'SCHEDULED', anna, sha);
  end if;

  insert into public.event_fighters (event_id, fighter_id, weight_class) values
    (ev.id, kis, 'Flyweight'), (ev.id, anna, 'Catchweight'), (ev.id, sha, 'Catchweight')
  on conflict do nothing;

  -- 4. co-main label moves to Shoaib Khan vs Ibrokhim Shoimov
  update public.bouts set bout_name = 'Co-Main Event · Flyweight · 56.7 kg'
   where event_id = ev.id and sho in (blue_fighter_id, red_fighter_id);

  -- 5. bout order from the sheet
  drop table if exists _fn19_order;
  create temp table _fn19_order (n int, a text, b text) on commit drop;
  insert into _fn19_order values
    (15, 'gaganpal singh dua', 'mehdi saremi'),
    (14, 'shoaib khan',        'ibrokhim shoimov'),
    (13, 'bishal sahu',        'kishor begur kumar'),
    (12, 'raj singh baghel',   'dzhavkharali nuraliev'),
    (11, 'ashish rawat',       'safarov yoqubjon'),
    (10, 'nitesh binha',       'koshish shrestha'),
    ( 9, 'alena ignateva',     'queenie mae paguio'),
    ( 8, 'adnan deshmukh',     'pratik shetty'),
    ( 7, 'sangramsingh godse', 'siddiqui altamash shahanawaz'),
    ( 6, 'kimson tony',        'sohail khan'),
    ( 5, 'kapil gupta',        'shaheen commando'),
    ( 4, 'thiaumuanlal guite', 'sachin singh'),
    ( 3, 'rohit raina',        'ajay sharma'),
    ( 2, 'abhishek',           'aryan adhana'),
    ( 1, 'anna safeeva',       'shalinee solanki');

  update public.bouts set bout_number = bout_number + 100 where event_id = ev.id;
  for r in select * from _fn19_order order by n loop
    select b.id into bid
      from public.bouts b
      join public.fighters f1 on f1.id in (b.blue_fighter_id, b.red_fighter_id)
      join public.fighters f2 on f2.id in (b.blue_fighter_id, b.red_fighter_id) and f2.id <> f1.id
     where b.event_id = ev.id
       and f1.name_key in (r.a, replace(r.a, 'godse', 'godase'))
       and f2.name_key = r.b
     limit 1;
    if bid is null then
      raise exception 'Bout % (% vs %) not found on Fight Night 19 — nothing changed.', r.n, r.a, r.b;
    end if;
    update public.bouts set bout_number = r.n where id = bid;
  end loop;
  if exists (select 1 from public.bouts where event_id = ev.id and bout_number > 100) then
    raise exception 'Fight Night 19 has a bout that is not on the official sheet — nothing changed.';
  end if;

  update public.events
     set pro_mma_bouts = (select count(*) from public.bouts b
                           where b.event_id = ev.id and b.discipline = 'MMA' and b.bout_type = 'PROFESSIONAL')
   where id = ev.id;

  raise notice 'Fight Night 19 card: % bouts', (select count(*) from public.bouts where event_id = ev.id);
end $$;

-- Check: the card as ScoreHUB and the website will show it (main event first)
select b.bout_number, b.discipline, b.bout_name, fb.name as blue_corner, coalesce(fr.name, 'TBA') as red_corner, b.status
  from public.bouts b
  join public.events e on e.id = b.event_id
  left join public.fighters fb on fb.id = b.blue_fighter_id
  left join public.fighters fr on fr.id = b.red_fighter_id
 where e.slug = 'wds-fight-night-19'
 order by b.bout_number desc;
