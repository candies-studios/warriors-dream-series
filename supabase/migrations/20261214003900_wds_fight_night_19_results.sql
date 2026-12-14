-- =============================================================================
-- WDS — 39: Fight Night 19 — official results (12 Dec 2026, CIDCO, Vashi)
--
-- From the official WDS 19 fight result sheet (green box = winner).
--
--   #  Winner                         Loser                          Method                    Rd  Time
--  15  Mehdi Saremi                   Gaganpal Singh Dua             TKO                        1  0:44
--  14  Shoaib Khan                    Ibrokhim Shoimov               Submission (RNC)           1  1:09
--  13  Bishal Sahu                    Kishor Begur Kumar             Split decision             3  5:00
--  12  Raj Singh Baghel               Dzhavkharali Nuraliev          Submission (heel hook)     1  3:19
--  11  Safarov Yoqubjon               Ashish Rawat                   Unanimous decision         3  5:00
--  10  Koshish Shrestha               Nitesh Binha                   KO                         2  1:47
--   9  Alena Ignateva                 Queenie Mae Paguio             Unanimous decision         3  5:00
--   8  Pratik Shetty                  Adnan Deshmukh                 Submission (RNC)           2  2:23
--   7  Sangramsingh Godase            Siddiqui Altamash Shahanawaz   TKO                        2  0:59
--   6  Sohail Khan                    Kimson Tony                    Unanimous decision         3  5:00
--   5  Shaheen Commando               Chhabi (Kapil) Gupta           TKO                        2  5:00 *
--   4  Sachin Singh                   Thiaumuanlal Guite             TKO                        2  3:47
--   3  Rohit Raina                    Ajay Sharma                    KO                         1  0:34
--   2  Abhishek                       Aryan Adhana                   Submission (guillotine)    1  4:18
--   1  Anna Safeeva (K1)              Shalinee Solanki               Unanimous decision         3  3:00
--
--   * the sheet says "10:00" (total fight time) = the end of round 2.
--
-- Bouts are matched by their two fighters. Every bout is marked COMPLETED and
-- FINAL, and the event is marked completed. Safe to re-run.
-- Run it once in Supabase -> SQL Editor.
-- =============================================================================

do $$
declare
  ev record; r record; b record; win uuid; n int := 0;
begin
  select id, event_date into ev from public.events where slug = 'wds-fight-night-19';
  if ev.id is null then raise exception 'Event wds-fight-night-19 not found'; end if;

  for r in
    select * from (values
      ('gaganpal singh dua', 'mehdi saremi',                 'mehdi saremi',        'TKO',                1,  44, null),
      ('shoaib khan',        'ibrokhim shoimov',             'shoaib khan',         'RNC',                1,  69, 'Submission (rear-naked choke)'),
      ('bishal sahu',        'kishor begur kumar',           'bishal sahu',         'DECISION_SPLIT',     3,  300, null),
      ('raj singh baghel',   'dzhavkharali nuraliev',        'raj singh baghel',    'SUBMISSION',         1,  199, 'Submission (heel hook)'),
      ('ashish rawat',       'safarov yoqubjon',             'safarov yoqubjon',    'DECISION_UNANIMOUS', 3,  300, null),
      ('nitesh binha',       'koshish shrestha',             'koshish shrestha',    'KO_HEAD',            2,  107, null),
      ('alena ignateva',     'queenie mae paguio',           'alena ignateva',      'DECISION_UNANIMOUS', 3,  300, null),
      ('adnan deshmukh',     'pratik shetty',                'pratik shetty',       'RNC',                2,  143, 'Submission (rear-naked choke)'),
      ('sangramsingh godse', 'siddiqui altamash shahanawaz', 'sangramsingh godse',  'TKO',                2,  59,  null),
      ('kimson tony',        'sohail khan',                  'sohail khan',         'DECISION_UNANIMOUS', 3,  300, null),
      ('kapil gupta',        'shaheen commando',             'shaheen commando',    'TKO',                2,  300, null),
      ('thiaumuanlal guite', 'sachin singh',                 'sachin singh',        'TKO',                2,  227, null),
      ('rohit raina',        'ajay sharma',                  'rohit raina',         'KO_HEAD',            1,  34,  null),
      ('abhishek',           'aryan adhana',                 'abhishek',            'SUBMISSION',         1,  258, 'Submission (guillotine choke)'),
      ('anna safeeva',       'shalinee solanki',             'anna safeeva',        'DECISION_UNANIMOUS', 3,  180, null)
    ) v(a, c, w, res, rnd, sec, note)
  loop
    select bo.id, bo.blue_fighter_id, bo.red_fighter_id into b
      from public.bouts bo
      join public.fighters fa on fa.id in (bo.blue_fighter_id, bo.red_fighter_id) and fa.name_key = r.a
      join public.fighters fc on fc.id in (bo.blue_fighter_id, bo.red_fighter_id) and fc.name_key = r.c
     where bo.event_id = ev.id;
    if b.id is null then raise exception 'Fight Night 19 bout not found: % vs %', r.a, r.c; end if;

    select f.id into win from public.fighters f
     where f.name_key = r.w and f.id in (b.blue_fighter_id, b.red_fighter_id);
    if win is null then raise exception 'Winner % not in bout % vs %', r.w, r.a, r.c; end if;

    update public.bouts set
      status        = 'COMPLETED',
      current_round = r.rnd,
      result_type   = r.res,
      winner_id     = win,
      end_round     = r.rnd,
      end_time_sec  = r.sec,
      result_note   = coalesce(r.note || '. ', '') || 'Official WDS Fight Night 19 results sheet.',
      result_status = 'final',
      completed_at  = coalesce(completed_at, (ev.event_date::timestamp + time '23:00') at time zone 'Asia/Kolkata'),
      finalized_at  = coalesce(finalized_at, now())
    where id = b.id;
    n := n + 1;
  end loop;

  update public.events set status = 'completed', card_updated_at = now() where id = ev.id;
  raise notice 'Fight Night 19: % results saved, event marked completed', n;
end $$;

-- Check: 15 rows, every one COMPLETED / final with a winner.
select b.bout_number as "#", fb.name as blue, fr.name as red, fw.name as winner,
       b.result_type, b.end_round as rd,
       (b.end_time_sec / 60) || ':' || lpad((b.end_time_sec % 60)::text, 2, '0') as time,
       b.status, b.result_status
  from public.bouts b
  join public.events e   on e.id = b.event_id
  join public.fighters fb on fb.id = b.blue_fighter_id
  join public.fighters fr on fr.id = b.red_fighter_id
  left join public.fighters fw on fw.id = b.winner_id
 where e.slug = 'wds-fight-night-19'
 order by b.bout_number desc;
