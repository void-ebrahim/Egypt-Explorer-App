# Supabase live verification

Verified on 22–23 December 2026 against project `ulnreozppjjafitcrmwc` with the Egypt Explorer Supabase connection.

## Confirmed live state

- API URL is `https://ulnreozppjjafitcrmwc.supabase.co`.
- Migration history contains `001_schema`, `002_seed_places`, `003_manual_trips_and_arabic`, and `20261222225342_phase3_trip_rpcs_and_auth_function_privileges`.
- Nine public tables are present and RLS is enabled on each.
- Ten policies cover owner-scoped access to profiles, trips, trip days, trip stops, favorites, visits, notifications, and chat messages. Places have a public read policy for anon and authenticated roles.
- The live trip schema includes `trips.is_manual` and the Arabic place columns.
- A unique index on `trip_days(trip_id, day_number)` already exists as `trip_days_trip_number_unique`. The new migration omits the redundant local index declaration.
- Edge Functions `assistant` and `generate-trip` are Active at version 1. Reading their deployed source returned an internal connector error, so their deployed source has not been compared with local files.
- The RPCs `save_trip_plan`, `create_generated_trip_plan`, and `reorder_trip_stops` are present. Each is SECURITY INVOKER, executable by `authenticated`, and unavailable to `anon`.
- `public.handle_new_user()` remains SECURITY DEFINER for its trigger use and is not executable by `anon` or `authenticated`.
- A transactional smoke test passed for generated-trip creation, manual trip create/update, and stop reordering. It was rolled back, so no test trip rows were retained.
- A transactional RLS check returned three rows for the owner UUID and zero for a different UUID.
- Both Edge Functions remain Active at version 1 with `verify_jwt` false. Their deployed source could not be retrieved for comparison with the local source.

## Security and performance findings

- The earlier direct-execution finding for `public.handle_new_user()` is resolved. The trigger remains in place, while direct execution is revoked from client roles.
- Leaked-password protection is disabled in Supabase Auth. This is a project dashboard setting and was not changed.
- The team chose to leave it disabled because Supabase lists leaked-password protection as a Pro Plan and above feature. No upgrade is requested, so it is excluded from the remaining Phase 3 work.
- The performance advisor lists five unused indexes. They were left untouched because the current data volume and workload do not establish that dropping them is beneficial.
- The health advisor returned no findings.

## Migration and remaining access boundary

A tracked forward-only migration is present at `supabase/migrations/20261222225342_phase3_trip_rpcs_and_auth_function_privileges.sql`. It combines the three trip RPC definitions and the privilege change above. It does not replay migrations 001–003 and does not create the duplicate trip-day index. Supabase migration history confirms it was applied to the intended project.

The project connection can now inspect and change the confirmed Egypt Explorer project. The SQL behavior checks above were performed transactionally, not through the signed-in mobile app. App-level create/edit/delete, reload persistence, and two-session isolation still need device verification.

## Required follow-up

1. On the Android app, verify manual trip create, update, delete and reload, generated-trip save/reopen, and route reorder.
2. Verify owner isolation from two distinct signed-in app sessions. Use test accounts and remove test data after the checks.
3. Compare deployed Edge Function source with the local source, then redeploy only if the project owner confirms the local changes are intended.
