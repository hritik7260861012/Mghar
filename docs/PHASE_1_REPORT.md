# MGARH — Phase 1 Report

> Historical report from the pre-Supabase implementation. Firebase references
> below describe the state at that time; see
> [SUPABASE_SETUP.md](SUPABASE_SETUP.md) for the current backend.

Date: 10 December 2026
Report type: evidence-based Phase 1 completion report

## Final status

> **TESTING COMPLETE – OWNER ACTIONS PENDING**

Local development, static analysis, automated tests and both target builds
completed successfully. The application is **not production-ready** because a
real Firebase project, service enablement, rules/function deployment, OTP
testing and store signing are owner actions that could not be performed with
the placeholder credentials available in this environment.

This status is deliberately not “PHASE 1 COMPLETE”: that label is reserved for
the point where the owner checklist in `docs/FIREBASE_SETUP.md` passes against
a real project.

## 1. Environment

| Item | Value |
| --- | --- |
| OS | Windows (win32), PowerShell |
| Flutter | 3.50.1 stable (framework `ae9b586f34`) |
| Dart | 3.14.0 |
| Node.js | 26.14.0 |
| npm | 11.21.3 |
| Java | OpenJDK 25.0.4.1 (Android Studio JBR) |
| Working directory | `E:\MGhar` |

## 2. Verification evidence

All commands were run from `E:\MGhar` on the final source tree.

| # | Command | Result |
| --- | --- | --- |
| 1 | `flutter pub get` | **Passed** — “Got dependencies!” (5 packages have newer versions outside current constraints) |
| 2 | `dart format lib test` | **Passed** — 94 files formatted, 0 changed |
| 3 | `flutter analyze` | **Passed** — “No issues found!” (18.9 s warm; 77.2 s cold) |
| 4 | `flutter test` | **Passed** — 33 tests, 0 failures |
| 5 | `flutter build web --release` | **Passed** — “√ Built build\web” (179.0 s; Wasm dry run succeeded, informational notice only) |
| 6 | `flutter build apk --debug` | **Passed** — “√ Built build\app\outputs\flutter-apk\app-debug.apk” (118.2 s) |
| 7 | `npm install` in `functions/` | **Passed** — 253 packages installed |
| 8 | `npm run build` in `functions/` | **Passed** — `tsc` completed with no errors |
| 9 | JSON validation of `firebase.json`, `firestore.indexes.json`, `.firebaserc.example`, `web/manifest.json` | **Passed** — all parse |
| 10 | `firebase emulators:exec --only firestore --project demo-mgarh` | **Passed** — emulator started, loaded rules/indexes, script exited 0 |
| 11 | `firebase emulators:exec --only storage --project demo-mgarh` | **Passed** — storage rules runtime started, script exited 0 |

### Build artifacts

| Artifact | Size | Path |
| --- | --- | --- |
| Android debug APK | 201,363,572 bytes (192.0 MB) | `build/app/outputs/flutter-apk/app-debug.apk` |
| Web release bundle | 41.6 MB total | `build/web/` |

The debug APK is large because it is unminified and contains all debug symbols;
release builds with `--split-per-abi` will be substantially smaller.

### Test inventory (33 tests)

| File | Focus |
| --- | --- |
| `test/core/validators_test.dart` | Address, mobile, password, confirm-password, name, PIN/OTP, public roles |
| `test/core/firebase_bootstrap_test.dart` | Placeholder detection and fail-closed bootstrap result |
| `test/core/route_guard_test.dart` | Public/protected routes, redirects, role isolation, `from` handling |
| `test/data/property_test.dart` | Firestore parsing, safe fallbacks, round-trip, search query params |
| `test/widget_test.dart` | Real app renders public home without fake data; first launch goes to onboarding |

## 3. Delivered scope

### Application

- 89 Dart files under `lib/`, 33 screen classes, 21 feature files.
- 338 localized strings for each of English and Hindi.
- Responsive breakpoints: mobile < 600, tablet 600–1023, desktop ≥ 1024,
  wide ≥ 1440.
- Material 3-style light/dark themes with blue/orange brand palette.
- Vector `MgLogo`; generated Android launcher and PWA icons.

### Screens

- Startup: splash with diagnostics, onboarding, unauthorized, not-found.
- Public: home, search, property details, privacy, terms, help.
- Auth: login (email + phone), register, OTP, forgot password, link phone.
- Renter: dashboard, favorites, bookings placeholder.
- Owner: dashboard, properties, add-property placeholder, verification
  placeholder, bookings placeholder.
- Admin: dashboard, users, properties, verifications, reports, audit logs,
  settings/notifications placeholders.
- Account: profile, profile edit, settings, language, notifications.

### Firebase foundation

- Fail-closed bootstrap (`FirebaseConfigValidator`) with localized banner.
- Auth: email/password, registration with renter/owner only, password reset,
  email verification, phone OTP, phone linking.
- Firestore repositories for users, properties, favorites, notifications,
  support and admin reads.
- Storage: profile image upload, verification document upload, delete.
- FCM: permission request, token registration/removal, foreground/opened
  streams, and a web service-worker template (`web/firebase-messaging-sw.js`).
- App Check: Android debug/release providers and web reCAPTCHA activation.
- Emulator wiring behind `MGARH_USE_FIREBASE_EMULATOR`.

### Security

- `firestore.rules`: deny-by-default; admin requires `request.auth.token.admin`;
  role/status/verification fields immutable from clients; active-account
  recheck; notifications limited to read flags; properties and sensitive
  collections are backend-write-only.
- `storage.rules`: default deny; profile image public-read/owner-write; listing
  media backend-write-only; verification documents owner/admin only; MIME and
  size limits.
- `functions/`: `setAdminClaim`, `bootstrapFirstAdmin`,
  `auditAdminSettingsWrite`; TypeScript compiles cleanly.
- No secrets committed; `.env.example` contains names only.

### Documentation

- `docs/PROJECT_AUDIT.md`
- `docs/ARCHITECTURE.md`
- `docs/FIREBASE_SETUP.md`
- `docs/DATABASE_SCHEMA.md`
- `docs/SECURITY_OVERVIEW.md`
- `README.md`, `CHANGELOG.md`, this report.
- `firebase.json`, `firestore.rules`, `storage.rules`,
  `firestore.indexes.json`, `.env.example`, `.firebaserc.example`.

## 4. What is intentionally not working yet

| Capability | Current behaviour | Why |
| --- | --- | --- |
| Firebase login/OTP | Disabled with a banner | Placeholder `firebase_options.dart` |
| Listings CRUD | Owner screens are placeholders | Phase 2 workflow |
| Bookings/chat/payments | Placeholders | Phase 2/3 |
| Admin moderation actions | Read-only dashboards + placeholders | Phase 2 backend + rules |
| Push delivery | Token storage only; no sender | Phase 2 Cloud Function |
| KYC review | Upload service exists; submission/review UI is placeholder | Phase 2 workflow |
| App Check enforcement | Activation only | Must observe production metrics first |
| Account deletion | Not implemented | Phase 2 backend workflow |
| iOS | Unsupported | Phase 1 targets Android/web |
| Store release | Debug APK only | Owner keystore/signing |

No fake data, demo users, simulated sessions or mock listings were added to
compensate for the missing backend.

## 5. Owner actions (blocking production)

1. Create the Firebase project and run `flutterfire configure`.
2. Enable Email/Password and Phone auth; add Android SHA fingerprints and web
   authorized domains.
3. Create Firestore and Storage; deploy `firestore.rules`, `storage.rules` and
   `firestore.indexes.json`.
4. Deploy `functions/` after `npm install && npm run build`.
5. Set `MGARH_BOOTSTRAP_ADMIN_EMAIL`, bootstrap the first admin, then remove
   the variable and redeploy.
6. Configure App Check providers; enable enforcement only after metrics look
   healthy.
7. Configure FCM web VAPID key and test token registration.
8. Run the full verification checklist in `docs/FIREBASE_SETUP.md` against the
   real project (registration, email verification, reset, OTP, favorites,
   admin gating, image upload, denied writes).
9. Add release signing, build an app bundle, and review store listings.
10. Add rules unit tests against the emulator before Phase 2 starts.

## 6. Known issues and notes

- `flutter analyze` is clean; earlier warnings were fixed rather than
  suppressed.
- Android builds on this Windows machine require `JAVA_HOME` to point at the
  Android Studio JBR. This is an environment requirement, not an app bug.
- Kotlin incremental-cache failures were observed once on Windows; they were
  resolved by disabling Kotlin incremental compilation and Gradle build caching
  in `android/gradle.properties`.
- The app uses the `material_ui` fork, not `package:flutter/material.dart`.
  Mixing both causes type conflicts (`MaterialApp`, `ThemeMode`,
  `GlobalMaterialLocalizations`).
- Firebase Messaging 17 deprecates `getToken`/`onTokenRefresh`/`deleteToken`;
  Phase 1 intentionally keeps the stable legacy token API (annotated
  `// ignore: deprecated_member_use`) until the Phase 2 backend contract is
  finalised.
- Firestore free-text search is currently client-side over the fetched page;
  it is not a full-text search engine.
- Firestore rules load successfully in the Firestore emulator, but no
  behavioural rules unit tests or real-project deployment were run. They must
  be deployed and tested by the owner before Phase 2.

## 7. Readiness matrix

| Area | Local evidence | Production ready |
| --- | --- | --- |
| Source compiles | `flutter analyze` clean | Yes |
| Automated tests | 33/33 passing | Local only |
| Web build | release build succeeds | Needs Firebase + hosting |
| Android build | debug APK succeeds | Needs signing + real config |
| Auth flows | Implemented, unit-tested guards | Needs real project + OTP |
| Firestore rules | Written; loaded by the emulator | Not deployed |
| Storage rules | Written; loaded by the storage emulator | Not deployed |
| Cloud Functions | TypeScript compiles | Not deployed |
| Localization | 338 strings × 2 locales | Yes |
| Accessibility/responsive | Responsive layouts, header fix verified by widget tests | Manual device audit pending |
| Security review | Documented | Owner deployment actions pending |

## 8. Recommended next steps

1. Complete the owner actions in section 5.
2. Run a device/browser manual QA pass (Android small phone, tablet, desktop
   web, dark mode, Hindi).
3. Add Firestore emulator rules tests.
4. Begin Phase 2: listing create/edit/moderation, owner verification workflow,
   booking requests and push delivery — each with its own rules and audit
   coverage.
5. Do not start Phase 3 payments/chat until Phase 2 security tests pass.

## 9. Conclusion

Phase 1 is a real, compiling, tested Flutter application with a coherent
architecture, complete navigation, localized UI, security rules and a backend
scaffold. The only remaining Phase 1 blockers are external: Firebase project
credentials, service configuration and deployment. Until those are provided,
the honest status is **TESTING COMPLETE – OWNER ACTIONS PENDING**.
