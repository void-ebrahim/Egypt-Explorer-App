-- Target: egypt-explorer-final (ulnreozppjjafitcrmwc).
-- The target already has a unique index on trip_days(trip_id, day_number).
begin;

-- Save a complete manually planned trip in one transaction.
-- The existing trips/trip_days/trip_stops RLS policies remain in force.
create or replace function public.save_trip_plan(p_trip_id bigint, p_plan jsonb)
returns bigint
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_trip_id bigint;
  v_start_date date;
  v_days integer;
  v_travelers integer;
  v_budget integer;
  v_destination text;
  v_start_city text;
  v_title text;
  v_stops jsonb;
begin
  if auth.uid() is null then
    raise exception 'Sign in before saving a trip.' using errcode = '42501';
  end if;
  if jsonb_typeof(p_plan) is distinct from 'object' then
    raise exception 'Trip plan must be an object.' using errcode = '22023';
  end if;

  v_title := nullif(btrim(p_plan ->> 'title'), '');
  v_destination := nullif(btrim(p_plan ->> 'destination'), '');
  v_start_city := nullif(btrim(p_plan ->> 'start_city'), '');
  v_start_date := (p_plan ->> 'start_date')::date;
  v_days := (p_plan ->> 'days')::integer;
  v_travelers := (p_plan ->> 'travelers')::integer;
  v_budget := (p_plan ->> 'budget')::integer;
  v_stops := coalesce(p_plan -> 'stops', '[]'::jsonb);

  if v_title is null or v_destination is null or v_start_city is null or v_start_date is null then
    raise exception 'Trip title, destination, starting city and date are required.' using errcode = '22023';
  end if;
  if v_start_date < current_date and (
    p_trip_id is null or not exists (
      select 1 from public.trips t
      where t.id = p_trip_id
        and t.user_id = auth.uid()
        and t.start_date = v_start_date
    )
  ) then
    raise exception 'Trip start date cannot be in the past.' using errcode = '22023';
  end if;
  if v_days is null or v_days not between 1 and 14
     or v_travelers is null or v_travelers not between 1 and 20
     or v_budget is null or v_budget < 0 then
    raise exception 'Trip duration, travelers or budget are outside the allowed range.' using errcode = '22023';
  end if;
  if jsonb_typeof(v_stops) is distinct from 'array' then
    raise exception 'Trip stops must be a list.' using errcode = '22023';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(v_stops) as entry(value)
    where entry.value ->> 'day_number' is null
       or (entry.value ->> 'day_number')::integer not between 1 and v_days
       or entry.value ->> 'place_id' is null
       or (entry.value ->> 'place_id')::bigint is null
       or entry.value ->> 'start_time' is null
       or (entry.value ->> 'start_time') !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'
  ) then
    raise exception 'A stop has an invalid day, place or start time.' using errcode = '22023';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(v_stops) as entry(value)
    group by (entry.value ->> 'day_number')::integer, (entry.value ->> 'place_id')::bigint
    having count(*) > 1
  ) then
    raise exception 'A place can only be added once to each trip day.' using errcode = '22023';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(v_stops) as entry(value)
    left join public.places p on p.id = (entry.value ->> 'place_id')::bigint
    where p.id is null
  ) then
    raise exception 'One of the selected places no longer exists.' using errcode = '22023';
  end if;

  if exists (
    with stop_times as (
      select
        (entry.value ->> 'day_number')::integer as day_number,
        extract(epoch from (entry.value ->> 'start_time')::time) / 60 as start_minute,
        extract(epoch from p.open_time::time) / 60 as opens_minute,
        case when p.close_time::time = '00:00' then 1440
          else extract(epoch from p.close_time::time) / 60 end as closes_minute,
        p.duration_hours * 60 as duration_minutes
      from jsonb_array_elements(v_stops) with ordinality as entry(value, ordinal)
      join public.places p on p.id = (entry.value ->> 'place_id')::bigint
    ), checked as (
      select *, lag(start_minute + duration_minutes)
        over (partition by day_number order by start_minute) as previous_end
      from stop_times
    )
    select 1
    from checked
    where start_minute < opens_minute
       or start_minute + duration_minutes > closes_minute
       or (previous_end is not null and start_minute < previous_end)
  ) then
    raise exception 'Visit times must fit opening hours and cannot overlap.' using errcode = '22023';
  end if;

  if p_trip_id is null then
    insert into public.trips (
      title, destination, start_city, days, travelers, budget, interests,
      total_cost, start_date, is_saved, is_manual
    ) values (
      v_title, v_destination, v_start_city, v_days, v_travelers, v_budget, '{}',
      0, v_start_date, true, true
    ) returning id into v_trip_id;
  else
    -- RLS scopes this row to auth.uid(); the explicit owner predicate documents
    -- the contract and the lock prevents concurrent saves from interleaving.
    update public.trips
    set title = v_title,
        destination = v_destination,
        start_city = v_start_city,
        days = v_days,
        travelers = v_travelers,
        budget = v_budget,
        start_date = v_start_date,
        is_saved = true,
        is_manual = true
    where id = p_trip_id and user_id = auth.uid()
    returning id into v_trip_id;
    if v_trip_id is null then
      raise exception 'Trip not found or access denied.' using errcode = '42501';
    end if;
  end if;

  -- Reconcile only the requested trip. The function is transactional, so any
  -- failed stop insert restores the previous plan unchanged.
  delete from public.trip_days where trip_id = v_trip_id and day_number > v_days;
  insert into public.trip_days (trip_id, day_number, city, label, title)
  select v_trip_id, series_day.day_number, day_place.city, day_place.city, day_place.city
  from generate_series(1, v_days) as series_day(day_number)
  left join lateral (
    select p.city
    from jsonb_array_elements(v_stops) with ordinality as entry(value, ordinal)
    join public.places p on p.id = (entry.value ->> 'place_id')::bigint
    where (entry.value ->> 'day_number')::integer = series_day.day_number
    order by entry.ordinal
    limit 1
  ) selected_city on true
  cross join lateral (select coalesce(selected_city.city, v_destination) as city) day_place
  on conflict (trip_id, day_number) do update
  set city = excluded.city, label = excluded.label, title = excluded.title;

  delete from public.trip_stops s
  using public.trip_days d
  where s.day_id = d.id and d.trip_id = v_trip_id;

  with input_stops as (
    select
      (entry.value ->> 'day_number')::integer as day_number,
      (entry.value ->> 'place_id')::bigint as place_id,
      (entry.value ->> 'start_time') as start_time,
      row_number() over (
        partition by (entry.value ->> 'day_number')::integer
        order by entry.ordinal
      )::integer as position
    from jsonb_array_elements(v_stops) with ordinality as entry(value, ordinal)
  )
  insert into public.trip_stops (day_id, place_id, position, start_time, duration_hours, cost, note)
  select d.id, p.id, s.position, s.start_time, p.duration_hours, p.price * v_travelers, null
  from input_stops s
  join public.trip_days d on d.trip_id = v_trip_id and d.day_number = s.day_number
  join public.places p on p.id = s.place_id;

  update public.trips t
  set total_cost = coalesce((
    select sum(s.cost)::integer
    from public.trip_days d
    join public.trip_stops s on s.day_id = d.id
    where d.trip_id = v_trip_id
  ), 0)
  where t.id = v_trip_id;

  return v_trip_id;
end;
$$;

revoke all on function public.save_trip_plan(bigint, jsonb) from public;
revoke all on function public.save_trip_plan(bigint, jsonb) from anon;
grant execute on function public.save_trip_plan(bigint, jsonb) to authenticated;

-- Save generated trips and their related rows in one transaction.
-- The existing trips, trip_days, and trip_stops RLS policies continue to
-- scope all writes to the signed-in owner.
create or replace function public.create_generated_trip_plan(p_plan jsonb)
returns bigint
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_trip_id bigint;
  v_title text;
  v_destination text;
  v_start_city text;
  v_days integer;
  v_travelers integer;
  v_budget integer;
  v_interests text[];
  v_days_plan jsonb;
  v_day jsonb;
  v_stop jsonb;
  v_day_id bigint;
  v_place public.places%rowtype;
  v_day_number integer := 0;
  v_position integer;
  v_day_cost numeric := 0;
  v_total_cost numeric := 0;
  v_start_minute numeric;
  v_end_minute numeric;
  v_open_minute numeric;
  v_close_minute numeric;
  v_previous_end numeric;
  v_stop_cost integer;
begin
  if auth.uid() is null then
    raise exception 'Sign in before generating a trip.' using errcode = '42501';
  end if;
  if jsonb_typeof(p_plan) is distinct from 'object' then
    raise exception 'Trip plan must be an object.' using errcode = '22023';
  end if;

  v_title := nullif(btrim(p_plan ->> 'title'), '');
  v_destination := nullif(btrim(p_plan ->> 'destination'), '');
  v_start_city := nullif(btrim(p_plan ->> 'start_city'), '');
  v_days := (p_plan ->> 'days')::integer;
  v_travelers := (p_plan ->> 'travelers')::integer;
  v_budget := (p_plan ->> 'budget')::integer;
  v_days_plan := p_plan -> 'days_plan';

  if v_title is null or v_destination is null or v_start_city is null then
    raise exception 'Trip title, destination, and starting city are required.' using errcode = '22023';
  end if;
  if v_days is null or v_days not between 1 and 14
     or v_travelers is null or v_travelers not between 1 and 20
     or v_budget is null or v_budget < 0 then
    raise exception 'Trip duration, travelers, or budget are outside the allowed range.' using errcode = '22023';
  end if;
  if jsonb_typeof(v_days_plan) is distinct from 'array' then
    raise exception 'Generated trip must contain one plan for each day.' using errcode = '22023';
  end if;
  if jsonb_array_length(v_days_plan) <> v_days then
    raise exception 'Generated trip must contain one plan for each day.' using errcode = '22023';
  end if;
  if jsonb_typeof(p_plan -> 'interests') is distinct from 'array' then
    raise exception 'Trip interests must be a list.' using errcode = '22023';
  end if;
  v_interests := coalesce(array(select jsonb_array_elements_text(p_plan -> 'interests')), '{}');

  insert into public.trips (
    title, destination, start_city, days, travelers, budget, interests,
    total_cost, start_date, is_saved
  ) values (
    v_title, v_destination, v_start_city, v_days, v_travelers, v_budget,
    v_interests, 0, current_date + 1, false
  ) returning id into v_trip_id;

  for v_day in
    select value from jsonb_array_elements(v_days_plan) with ordinality as day(value, ordinal)
    order by ordinal
  loop
    v_day_number := v_day_number + 1;
    if jsonb_typeof(v_day) is distinct from 'object'
       or nullif(btrim(v_day ->> 'city'), '') is null
       or nullif(btrim(v_day ->> 'label'), '') is null
       or nullif(btrim(v_day ->> 'title'), '') is null
       or jsonb_typeof(v_day -> 'stops') is distinct from 'array' then
      raise exception 'A trip day is missing its city, label, title, or stops.' using errcode = '22023';
    end if;

    insert into public.trip_days (trip_id, day_number, city, label, title)
    values (v_trip_id, v_day_number, v_day ->> 'city', v_day ->> 'label', v_day ->> 'title')
    returning id into v_day_id;

    v_day_cost := 0;
    v_previous_end := null;
    v_position := 0;
    for v_stop in
      select value from jsonb_array_elements(v_day -> 'stops') with ordinality as stop(value, ordinal)
      order by ordinal
    loop
      v_position := v_position + 1;
      if jsonb_typeof(v_stop) is distinct from 'object'
         or coalesce(v_stop ->> 'place_id', '') !~ '^[0-9]+$'
         or coalesce(v_stop ->> 'start_time', '') !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$' then
        raise exception 'A generated stop has an invalid place or start time.' using errcode = '22023';
      end if;

      select * into v_place
      from public.places p
      where p.id = (v_stop ->> 'place_id')::bigint;
      if not found then
        raise exception 'One of the selected places no longer exists.' using errcode = '22023';
      end if;

      v_start_minute := split_part(v_stop ->> 'start_time', ':', 1)::numeric * 60
        + split_part(v_stop ->> 'start_time', ':', 2)::numeric;
      v_end_minute := v_start_minute + v_place.duration_hours * 60;
      v_open_minute := extract(hour from v_place.open_time::time) * 60
        + extract(minute from v_place.open_time::time);
      v_close_minute := extract(hour from v_place.close_time::time) * 60
        + extract(minute from v_place.close_time::time);
      if v_close_minute = 0 then
        v_close_minute := 1440;
      end if;
      if v_start_minute < v_open_minute or v_end_minute > v_close_minute
         or (v_previous_end is not null and v_start_minute < v_previous_end) then
        raise exception 'Visit times must fit opening hours and cannot overlap.' using errcode = '22023';
      end if;

      v_stop_cost := v_place.price * v_travelers;
      v_day_cost := v_day_cost + v_stop_cost;
      v_total_cost := v_total_cost + v_stop_cost;
      if v_budget > 0 and v_day_cost > v_budget::numeric / v_days then
        raise exception 'Generated trip exceeds its daily budget.' using errcode = '22023';
      end if;

      insert into public.trip_stops (
        day_id, place_id, position, start_time, duration_hours, cost, note
      ) values (
        v_day_id, v_place.id, v_position, v_stop ->> 'start_time',
        v_place.duration_hours, v_stop_cost, nullif(v_stop ->> 'note', '')
      );
      v_previous_end := v_end_minute;
    end loop;
  end loop;

  update public.trips
  set total_cost = v_total_cost::integer
  where id = v_trip_id;

  -- Keep the previous behavior of retaining only the latest generated trip
  -- among the current user's unsaved trips. Saved trips remain untouched.
  delete from public.trips
  where user_id = auth.uid() and is_saved = false and id <> v_trip_id;

  return v_trip_id;
end;
$$;

revoke all on function public.create_generated_trip_plan(jsonb) from public;
revoke all on function public.create_generated_trip_plan(jsonb) from anon;
grant execute on function public.create_generated_trip_plan(jsonb) to authenticated;

-- Reorder one day's stops atomically.
-- The function keeps the caller's time slots and validates every place again so
-- a drag operation cannot persist an invalid or partially updated route.
create or replace function public.reorder_trip_stops(p_day_id bigint, p_stops jsonb)
returns bigint
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_trip_id bigint;
  v_existing_count integer;
begin
  if auth.uid() is null then
    raise exception 'Sign in before changing a route.' using errcode = '42501';
  end if;
  if jsonb_typeof(p_stops) is distinct from 'array' then
    raise exception 'Stops must be a list.' using errcode = '22023';
  end if;
  if exists (
    select 1
    from jsonb_array_elements(p_stops) as entry(value)
    where coalesce(entry.value ->> 'id', '') !~ '^[0-9]+$'
       or coalesce(entry.value ->> 'position', '') !~ '^[1-9][0-9]*$'
       or coalesce(entry.value ->> 'start_time', '') !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'
  ) then
    raise exception 'A stop has an invalid id, position, or start time.' using errcode = '22023';
  end if;

  select d.trip_id into v_trip_id
  from public.trip_days d
  join public.trips t on t.id = d.trip_id
  where d.id = p_day_id and t.user_id = auth.uid()
  for update of d;
  if v_trip_id is null then
    raise exception 'Day not found or access denied.' using errcode = '42501';
  end if;
  -- Serialize route edits for this day before validating or changing its rows.
  perform 1
  from public.trip_stops s
  where s.day_id = p_day_id
  for update;

  select count(*)::integer into v_existing_count
  from public.trip_stops s
  where s.day_id = p_day_id;
  if jsonb_array_length(p_stops) <> v_existing_count then
    raise exception 'The route changed. Reload the day and try again.' using errcode = '40901';
  end if;
  if exists (
    select 1
    from jsonb_array_elements(p_stops) as entry(value)
    where (entry.value ->> 'position')::integer > v_existing_count
  ) then
    raise exception 'Stop positions must be consecutive and start at one.' using errcode = '22023';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(p_stops) as entry(value)
    group by (entry.value ->> 'id')::bigint
    having count(*) > 1
  ) or exists (
    select 1
    from jsonb_array_elements(p_stops) as entry(value)
    group by (entry.value ->> 'position')::integer
    having count(*) > 1
  ) then
    raise exception 'Each stop and position must appear exactly once.' using errcode = '22023';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(p_stops) as entry(value)
    left join public.trip_stops s
      on s.id = (entry.value ->> 'id')::bigint and s.day_id = p_day_id
    where s.id is null
  ) then
    raise exception 'A stop does not belong to this day.' using errcode = '42501';
  end if;

  if exists (
    with submitted as (
      select
        (entry.value ->> 'id')::bigint as stop_id,
        (entry.value ->> 'position')::integer as position,
        (entry.value ->> 'start_time') as start_time
      from jsonb_array_elements(p_stops) as entry(value)
    ), stop_times as (
      select
        s.stop_id,
        s.position,
        s.start_time,
        extract(epoch from s.start_time::time) / 60 as start_minute,
        extract(epoch from p.open_time::time) / 60 as opens_minute,
        case when p.close_time = '00:00' then 1440
          else extract(epoch from p.close_time::time) / 60 end as closes_minute,
        p.duration_hours * 60 as duration_minutes
      from submitted s
      join public.trip_stops ts on ts.id = s.stop_id and ts.day_id = p_day_id
      join public.places p on p.id = ts.place_id
    ), checked as (
      select *,
        lag(start_minute + duration_minutes)
          over (order by start_minute, position) as previous_end_by_time,
        lag(start_minute + duration_minutes)
          over (order by position) as previous_end_by_position
      from stop_times
    )
    select 1
    from checked
    where start_minute < opens_minute
       or start_minute + duration_minutes > closes_minute
       or (previous_end_by_time is not null and start_minute < previous_end_by_time)
       or (previous_end_by_position is not null and start_minute < previous_end_by_position)
  ) then
    raise exception 'Visit times must fit opening hours and cannot overlap.' using errcode = '22023';
  end if;

  update public.trip_stops target
  set position = submitted.position,
      start_time = submitted.start_time
  from (
    select
      (entry.value ->> 'id')::bigint as stop_id,
      (entry.value ->> 'position')::integer as position,
      (entry.value ->> 'start_time') as start_time
    from jsonb_array_elements(p_stops) as entry(value)
  ) as submitted
  where target.id = submitted.stop_id and target.day_id = p_day_id;

  return p_day_id;
end;
$$;

revoke all on function public.reorder_trip_stops(bigint, jsonb) from public;
revoke all on function public.reorder_trip_stops(bigint, jsonb) from anon;
grant execute on function public.reorder_trip_stops(bigint, jsonb) to authenticated;

do $phase3_verify$
begin
  if (select count(*) from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and (p.proname,md5(p.prosrc)) in (('save_trip_plan','c4fdc88a6c79f27410e45ac0947ba8f2'),('create_generated_trip_plan','4c521b4d391e2a8513f017cc27b6c105'),('reorder_trip_stops','e5257d1177d92b60d8cbb2ff78482095')) and not p.prosecdef and has_function_privilege('authenticated',p.oid,'EXECUTE') and not has_function_privilege('anon',p.oid,'EXECUTE')) <> 3 then
    raise exception 'Phase 3 definitions or grants differ from the reviewed source';
  end if;
end
$phase3_verify$;

commit;
