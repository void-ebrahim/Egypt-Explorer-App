# Egypt Explorer Phase 3 delivery checklist

Last updated: 23 December 2026.

This checklist separates local implementation evidence from live service and device verification. A green box means the stated evidence exists. It does not imply that another layer was tested.

## Phase 1 — concept and design

- [x] The project report describes the application goals and intended users.
- [x] Local source contains paths for functional requirements FR-01 through FR-18.
- [ ] A public link to the interactive Figma or Canva design is still needed to verify the design deliverable.
- [x] The Flutter app includes the navy, gold, beige, and Manrope visual system.

## Phase 2 — interface, navigation, and documentation

- [x] Authentication, five-tab navigation, Explore, place details, maps, assistant, profile, and manual trip editor exist in the local source.
- [x] Shared widgets and common loading, empty, form-validation, and recovery states are present.
- [x] Arabic and RTL settings, Arabic labels and search aliases for the 24 seeded places, and basic Arabic assistant responses are implemented locally.
- [x] Fresh local checks completed: Flutter 38/38 tests, Dart analysis with no issues, and Node 9/9 tests.
- [ ] Narrow-layout widget coverage exists, but broad device overflow checks and comparison against every Phase 1 screen remain incomplete.
- [x] The two authentication screen captures were visually reviewed and are legible.
- [ ] Feature screenshots from authenticated app flows are still required.

## Phase 3 — final app and integration

- [x] Local manual-trip UI and client code support create, edit, delete, stop changes, day moves, and validation. Local tests cover the implemented behavior.
- [x] Upcoming and past trip grouping and notification deletion have local implementations.
- [x] Local planner tests cover opening hours, visit overlap, and daily budget checks.
- [x] A forward-only migration is prepared with save, generated-trip, and stop-reorder RPC definitions.
- [x] The forward-only migration was applied to the confirmed live project. All three trip RPCs are present as SECURITY INVOKER, executable by authenticated users, and unavailable to anon.
- [x] The release APK with Android internet permission was rebuilt and installed. The user confirmed that account creation and sign-in succeeded.
- [ ] Signed-in CRUD through the app, persistence after app restart, generated-trip saving, stop reorder, and cross-account isolation through two actual app sessions remain unverified.
- [x] The configured URL and publishable key pair successfully read from the public places table.
- [x] Live schema inspection confirmed RLS on all nine public tables and ten ownership/read policies.
- [ ] The deployed Edge Function source could not be retrieved for comparison with the local source.
- [ ] Full feature screenshots and a rehearsed live demonstration remain open.

## Supabase security review

- [x] Direct execution of `public.handle_new_user()` is revoked for anon and authenticated roles. The signup trigger remains intact.
- [x] Team decision documented: leave leaked-password protection off because Supabase lists it as a Pro Plan and above feature; no plan upgrade is requested.
- [x] Review five unused-index notices before making any index changes. No indexes were removed.

## Report, presentation, and repository

- [ ] Refresh and verify the report and presentation after the signed-in app tests and Edge Function review.
- [x] Keep files local. Do not push or change repository visibility unless the user gives a new instruction.
- [x] The team requested that individual contribution records be excluded. This checklist does not fabricate or create them.
- [ ] Decide speaking roles after implementation and testing, as requested.

## Live baseline and safe migration

The live project is `ulnreozppjjafitcrmwc`. Its migration history includes the three baseline migrations and `20261222225342_phase3_trip_rpcs_and_auth_function_privileges`. The current local forward migration uses this same version and name.

The live database already has a unique index on `trip_days(trip_id, day_number)`. The forward migration omitted that duplicate index. The migration was applied to the confirmed project. Its RPC behavior and RLS isolation were smoke-tested in a rolled-back transaction, so test rows were not retained.

The final security review no longer reports direct public execution of `handle_new_user`. Leaked-password protection remains disabled, and five indexes are reported as unused. Those indexes were left in place pending workload evidence.

## Closure order

1. [x] Confirm project identity and API URL, and verify the public places read.
2. [x] Inspect live tables, migration history, RLS policies, and advisor findings.
3. [x] Prepare a forward-only migration with the three missing RPCs and restricted direct execution of the auth helper.
4. [x] Apply the migration through a write-authorized connection to the correct project.
5. [x] Verify RPC presence and privileges. Run transactional RPC smoke tests and a two-UUID RLS check. [ ] Still run signed-in app CRUD and persistence checks with two real app sessions.
6. [x] Rebuild and install the APK. [ ] Capture authenticated feature evidence and rehearse the full demo after app-level checks.
7. [ ] Refresh the final report and presentation after the remaining live app checks. Decide speaking roles last.
