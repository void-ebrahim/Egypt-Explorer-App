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
