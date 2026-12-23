-- Save a complete manually planned trip in one transaction.
-- The existing trips/trip_days/trip_stops RLS policies remain in force.
create unique index if not exists trip_days_trip_id_day_number_key
  on public.trip_days (trip_id, day_number);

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
