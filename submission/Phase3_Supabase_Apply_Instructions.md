# Phase 3 Supabase migration record

The live project is `ulnreozppjjafitcrmwc`. The forward-only Phase 3 migration has already been applied as version `20261222225342`. Do not reapply it to this project.

A forward-only migration is prepared at:

`supabase/migrations/20261222225342_phase3_trip_rpcs_and_auth_function_privileges.sql`

It creates these RPCs:

- `save_trip_plan(bigint, jsonb)`
- `create_generated_trip_plan(jsonb)`
- `reorder_trip_stops(bigint, jsonb)`

It also revokes direct public-client execution on `public.handle_new_user()`, which is invoked by the auth-user creation trigger. The trigger remains intact.

The live project already has a unique index on `trip_days(trip_id, day_number)`. The prepared migration does not create a duplicate.

## Verification completed

- Supabase migration history confirms the migration is deployed.
- All three RPCs use SECURITY INVOKER, can be executed by `authenticated`, and cannot be executed by `anon`.
- A transactional smoke test passed for generated-trip create, manual trip create/update, and stop reordering. It was rolled back and left no test trips.
- An RLS check returned three rows for the owner UUID and zero rows for another UUID.
- The user confirmed account creation and sign-in from the rebuilt Android APK.

## Still to verify

Test manual-trip create, edit, delete, and reload persistence from the signed-in app. Test generated-trip save/reopen, route reorder, and cross-account isolation in two separate app sessions. Compare the deployed Edge Function source against local source before any redeployment. The Edge Function source retrieval currently returns an internal connector error.
