# Android emulator smoke test

Date: 21 December 2026

- Device: `Medium_Phone_API_37.0` (`emulator-5554`), 1080 × 2400.
- Installed release artifact: `build/app/outputs/flutter-apk/app-release.apk`.
- Install and launch: passed. The app process remained alive after launch.
- Sign-in screen: opened; accessibility text exposes the title, email/password fields, sign-in action, and create-account action.
- Create-account screen: opened; accessibility text exposes the full-name, email, and password fields and the create-account action.
- Empty-form check: pressing Create account with no values showed the client-side validation message “Please enter your full name.” No account request was submitted.
- Captured files: `submission/screenshots/sign_in_smoke.png` and `submission/screenshots/create_account_smoke.png`. The screenshots were not opened or visually reviewed, per the project review constraint.
- Crash log check: no `FATAL EXCEPTION`, `E/flutter`, or `FlutterError` entries were found in the sampled logcat output.

## Rebuilt APK with matched backend configuration

- Rebuilt the release APK after aligning the local URL and publishable key to `ulnreozppjjafitcrmwc`.
- Reinstalled it on `Medium_Phone_API_37.0`; the sign-in screen and create-account screen opened.
- Empty create-account submission displayed “Please enter your full name.” No account request was sent.
- Captured fresh screenshots: `sign_in_smoke.png` and `create_account_smoke.png`.
- A direct read-only request to `public.places` using the configured publishable key returned one row. This verifies the URL/key pair and public table access.
- The saved sign-in and create-account screenshots were reviewed visually on 22 December. Both layouts are clear with no clipped text, overlapping controls, or broken image framing.
- No `FATAL EXCEPTION`, `E/flutter`, `FlutterError`, `HandshakeException`, or `SocketException` was found in the sampled log output.

The deployed project is healthy and its tables/RLS policies are present. The Phase 3 trip RPC functions are now deployed. Authenticated app CRUD, route reorder, generated-trip save, two-account app-session isolation, and feature screenshots remain unverified.

## Follow-up verification — 23 December 2026

- Added `android.permission.INTERNET` to the Android manifest and rebuilt the release APK.
- Installed the rebuilt APK on the running Android emulator and opened the sign-in and create-account screens.
- The user then completed a real account registration and reported that the app signed in successfully. No account credentials or personal details were recorded in this test note.
- Flutter tests passed 38/38 and `flutter analyze` reported no issues. The Node function/planner tests passed 9/9.
- This confirms authentication and app connectivity for signup. It does not yet confirm trip CRUD, reload persistence, generated-plan saving, or two-account isolation through the mobile UI.
