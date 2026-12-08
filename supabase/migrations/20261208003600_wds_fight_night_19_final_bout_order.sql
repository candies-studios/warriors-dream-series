-- =============================================================================
-- WDS — 36: Fight Night 19 — final bout order from the official sheet (8 Dec 2026)
--
--   15 MAIN EVENT  Gaganpal Singh Dua    vs Mehdi Saremi               Light Heavyweight 93.0 kg
--   14 CO-MAIN     Surbala Laishram      vs Shalinee Solanki           Catchweight 54 kg
--   13             Shoaib Khan           vs Ibrokhim Shoimov           Flyweight 56.7 kg
--   12             Bishal Sahu           vs Jake Bron                  Flyweight 56.7 kg
--   11             Raj Singh Baghel      vs Dzhavkharali Nuraliev      Bantamweight 61.2 kg
--   10             Ashish Rawat          vs Safarov Yoqubjon           Flyweight 56.7 kg
--    9             Nitesh Binha          vs Koshish Shrestha           Lightweight 70.3 kg   (was bout 2)
--    8             Alena Ignateva        vs Queenie Mae Paguio         Catchweight 50 kg
--    7             Adnan Deshmukh        vs Pratik Shetty              Welterweight 77.1 kg
--    6             Sangramsingh Godase   vs Siddiqui Altamash Shahanawaz  Flyweight 56.7 kg
--    5             Kimson Tony           vs Sohail Khan                Welterweight 77.1 kg
--    4             Chhabi (Kapil) Gupta  vs Shaheen Commando           Featherweight 65.8 kg
--    3             Thiaumuanlal Guite    vs Sachin Singh               Flyweight 56.7 kg
--    2             Rohit Raina           vs Ajay Sharma                Bantamweight 61.2 kg
--    1             Abhishek              vs Aryan Adhana               CATCHWEIGHT 80 KG     (was Welterweight 77.1 kg)
--
-- Bouts are matched by their fighters, so it does not matter what number a bout
-- has now. Officials already assigned stay with their bouts.
-- Stops without changing anything if a Fight Night 19 bout has started or has
-- scores, or if a bout from the list above can't be found. Safe to re-run.
-- Run it once in Supabase -> SQL Editor.
-- =============================================================================

do $$
declare
  ev uuid; blocked int; r record; bid uuid; n_found int := 0;
begin
  select id into ev from public.events where slug = 'wds-fight-night-19';
  if ev is null then raise exception 'Event wds-fight-night-19 not found'; end if;

  select count(*) into blocked from public.bouts b
   where b.event_id = ev
     and (b.status in ('LIVE','COMPLETED') or exists (select 1 from public.round_scores s where s.bout_id = b.id));
  if blocked > 0 then
    raise exception 'Fight Night 19 already has % bout(s) started or scored — nothing changed.', blocked;
  end if;

  drop table if exists _fn19_order;
  create temp table _fn19_order (n int, a text, b text) on commit drop;
  -- a / b = one fighter of each pair (name as stored in ScoreHUB, lower case)
  insert into _fn19_order values
    (15, 'gaganpal singh dua',  'mehdi saremi'),
    (14, 'surbala devi laishram','shalinee solanki'),
    (13, 'shoaib khan',         'ibrokhim shoimov'),
    (12, 'bishal sahu',         'jake bron'),
    (11, 'raj singh baghel',    'dzhavkharali nuraliev'),
    (10, 'ashish rawat',        'safarov yoqubjon'),
    ( 9, 'nitesh binha',        'koshish shrestha'),
    ( 8, 'alena ignateva',      'queenie mae paguio'),
    ( 7, 'adnan deshmukh',      'pratik shetty'),
    ( 6, 'sangramsingh godse',  'siddiqui altamash shahanawaz'),
    ( 5, 'kimson tony',         'sohail khan'),
    ( 4, 'kapil gupta',         'shaheen commando'),
    ( 3, 'thiaumuanlal guite',  'sachin singh'),
    ( 2, 'rohit raina',         'ajay sharma'),
    ( 1, 'abhishek',            'aryan adhana');

  -- park every bout number out of the way first, then give each pair its number
  update public.bouts set bout_number = bout_number + 100 where event_id = ev;

  for r in select * from _fn19_order order by n loop
    select b.id into bid
      from public.bouts b
      join public.fighters f1 on f1.id in (b.blue_fighter_id, b.red_fighter_id)
      join public.fighters f2 on f2.id in (b.blue_fighter_id, b.red_fighter_id) and f2.id <> f1.id
     where b.event_id = ev
       and f1.name_key in (r.a, replace(r.a, 'surbala devi', 'surbala'), replace(r.a, 'godse', 'godase'))
       and f2.name_key = r.b
     limit 1;
    if bid is null then
      raise exception 'Bout % (% vs %) not found on Fight Night 19 — nothing changed.', r.n, r.a, r.b;
    end if;
    update public.bouts set bout_number = r.n where id = bid;
    n_found := n_found + 1;
  end loop;

  if exists (select 1 from public.bouts where event_id = ev and bout_number > 100) then
    raise exception 'Fight Night 19 has a bout that is not on the official sheet — nothing changed.';
  end if;

  -- Bout 1 weight: Catchweight 80 kg
  update public.bouts b
     set bout_name = 'Catchweight · 80 kg', weight_class = 'Catchweight'
   where b.event_id = ev and b.bout_number = 1;
  update public.event_fighters ef
     set weight_class = 'Catchweight'
    from public.bouts b
   where b.event_id = ev and b.bout_number = 1
     and ef.event_id = ev and ef.fighter_id in (b.blue_fighter_id, b.red_fighter_id);

  raise notice 'Fight Night 19: % bouts in the official order', n_found;
end $$;

-- Check: the card as ScoreHUB and the website will show it (main event first)
select b.bout_number, b.bout_name, fb.name as blue_corner, coalesce(fr.name, 'TBA') as red_corner, b.status
  from public.bouts b
  join public.events e on e.id = b.event_id
  left join public.fighters fb on fb.id = b.blue_fighter_id
  left join public.fighters fr on fr.id = b.red_fighter_id
 where e.slug = 'wds-fight-night-19'
 order by b.bout_number desc;
