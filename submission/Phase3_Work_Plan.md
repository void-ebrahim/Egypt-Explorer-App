# Phase 3 work plan

## Implemented locally

The application now includes a dated manual-trip workflow. Users can create a trip, place stops on days, change visit times, move and reorder stops, edit a saved plan, and delete it. Local Flutter tests cover the client behavior. Planner tests check opening hours, schedule overlap, and daily budget rules.

A forward-only migration combines the three required RPC definitions. It does not replay the initial schema, seed data, or the existing live migration named `003_manual_trips_and_arabic`. The migration also avoids creating an index that already exists in the live schema.

## Acceptance criteria

- A signed-in user can create a trip with a title, start city, destination, start date, duration, traveler count, and budget.
- Manual trips and their day and stop records save atomically and remain available after reopening the app.
- The user can edit trip details, add or remove places, change visit times, reorder or move stops, and delete the trip.
- Forms validate input and preserve user-entered content after recoverable failures.
- RLS enforces trip ownership for two independent accounts.
- The generated plan saves atomically and the route reorder RPC checks ownership and schedule constraints.
- Automated and device checks cover the above flows, with screenshots from the verified app.

## Verified status

The configured project URL is `https://ulnreozppjjafitcrmwc.supabase.co`. The live database contains nine RLS-enabled public tables, ten owner/read policies, the expected trip columns, and the existing unique trip-day index. Migration `20261222225342_phase3_trip_rpcs_and_auth_function_privileges` is applied. Its three RPCs are present as SECURITY INVOKER, executable by authenticated, and unavailable to anon.

The deployed `assistant` and `generate-trip` functions are Active at version 1. The connector failed while retrieving their source, so local and deployed function source have not been compared.

RPC smoke checks for generated trip creation, manual create/update, and stop reordering passed inside a rolled-back transaction. An RLS check returned three rows for the owner UUID and zero for a different UUID. The user confirmed that account registration and sign-in work in the rebuilt APK.

## Next steps

1. Test signed-in manual-trip CRUD, reload persistence, generated-trip save/reopen, route reorder, favourites, visits, and notifications in the mobile app.
2. Verify cross-account isolation through two signed-in app sessions. Clean up test records after the checks.
3. Compare deployed Edge Function source with local files. The source-fetch tool currently returns an internal error. Review the deployed `verify_jwt=false` setting together with the deployed handler's own authentication checks.
4. Enable leaked-password protection in Supabase Auth after approval.
5. Capture authenticated feature evidence, rehearse the demo, then update the report and presentation from verified outcomes.
6. Choose speaking roles at the end. Keep repository edits local, omit contribution records, and leave repository visibility unchanged.

## Known boundaries

The available evidence includes a successful public places read, successful account creation/sign-in, and visual checks of the authentication screens. It does not include signed-in feature tests through the mobile UI. The migration was applied to production. RPC and RLS checks were rolled back, leaving no test trip data. Flutter tests passed 38/38, full `flutter analyze` reported no issues, and Node tests passed 9/9 on 23 December 2026.
