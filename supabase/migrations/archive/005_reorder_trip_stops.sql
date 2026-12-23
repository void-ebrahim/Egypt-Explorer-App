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
