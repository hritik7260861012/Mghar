# Changelog

All notable changes to MGARH are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and the project uses semantic versioning.

## [Unreleased] – Supabase free-tier migration

### Changed

- Replaced Firebase (Auth, Cloud Firestore, Cloud Storage, Cloud Functions,
  FCM, App Check) with **Supabase** on the free tier: `supabase_flutter`,
  email/password auth, Postgres + Row Level Security, Storage buckets and
  Realtime in-app notifications.
- Added `supabase/migrations/0001_init.sql` with all tables, column-protection
  triggers, RLS policies, Storage bucket policies and `SECURITY DEFINER` RPCs
  (`create_my_profile`, `save_property`, `delete_property`,
  `moderate_property`, `submit_owner_verification`,
  `review_owner_verification`, `delete_my_account`, `broadcast_notification`).
- Datasources and repositories migrated to `Supabase*` implementations with
  snake_case ↔ camelCase mappers; models and `Unavailable*` fallbacks preserved.
- Configuration switched to `MGARH_SUPABASE_URL` / `MGARH_SUPABASE_ANON_KEY`
  `--dart-define`s; bootstrap validates credentials and fails closed with a
  localized setup banner.
- Error mapper now translates Supabase Auth/PostgREST/Storage errors
  (including custom `MG4xx` SQLSTATEs).
- Phone OTP and remote push are disabled gracefully on the free tier (no SMS
  provider / push server); notifications are in-app via Realtime.
- Docs and tests updated (`docs/SUPABASE_SETUP.md`, schema, security,
  architecture, `supabase_bootstrap_test.dart`, `error_mapper_test.dart`).
- Removed Firebase configuration, rules, functions and platform files.

## [1.1.0] – 2026-12-22

### Added

- **Owner listing CRUD:** `OwnerPropertyFormScreen` (create/edit listing with
  multi-photo upload, category/furnishing/availability fields, draft save and
  submit-for-review), `OwnerPropertiesScreen` actions (edit, submit, delete,
  status badge, rejection reason) and `PropertyDraft`/`PropertyDraftValidator`
  shared with the backend validation rules.
- **Admin moderation:** approve/reject pending listings with an owner-visible
  reason, approve/reject owner verifications with reviewer notes and private
  document viewer, and an admin broadcast notification composer.
- **Owner verification:** `OwnerVerificationScreen` showing status, reviewer
  notes and document upload/resubmission; new `VerificationRepository` and
  `VerificationDataSource`.
- **Account deletion:** Settings → Delete account with confirmation and
  recent-login handling (`AuthRepository.deleteAccount`, `AuthController`).
- **Cloud Functions (callables, `asia-south1`):** `saveProperty`,
  `deleteProperty`, `moderateProperty`, `submitOwnerVerification`,
  `reviewOwnerVerification`, `deleteMyAccount`, `broadcastNotification`.
  Backend validation helpers, fixed-window rate limiter
  (`rate_limits/{action}_{uid}`), audit logging, in-app notifications and FCM
  multicast delivery with invalid-token cleanup.
- **Push delivery fix:** device docs now store the raw FCM token in `token`
  (rules allow-list + validation updated); platform labels normalized to
  `android`/`ios`/`web`/`other`.
- **Storage:** listing images under `properties/{id}/images/` are writable by
  the active property owner via cross-service rules; videos remain
  backend-only. `MediaStorageService.uploadPropertyImage`/`getDownloadUrl`.
- **Client data layer:** `CallableDataSource`/`FirebaseCallableDataSource`
  wired in `AppDependencies`, `cloud_functions` dependency, functions emulator
  wiring, `ErrorMapper` mapping for `FirebaseFunctionsException`
  (`rateLimited`, `preconditionFailed`, `requires-recent-login`).
- **Indexes:** `owner_verifications` (`status`, `submittedAt`) and
  `properties` (`ownerId`, `status`, `createdAt`).
- **Localization:** English + Hindi strings for listing form, verification,
  moderation, broadcast and account deletion.
- **Tests:** property validator unit tests, Cloud Functions error-mapping
  tests, and 17 emulator rules tests for Firestore + Storage
  (`cd functions && npm run test:rules`).
- **Docs:** Phase 2 updates to README, database schema, security overview,
  Firebase setup and `docs/PHASE_2_REPORT.md`.

### Changed

- Admin dashboard notice now describes live moderation instead of read-only
  Phase 1 placeholders.
- Owner dashboard shows real verification status.
- Settings version label updated to Phase 2.
- `OwnerFeaturePlaceholderScreen` removed; owner add/edit/verification routes
  now open real screens. Admin notifications route opens the broadcast screen.
- `firestore.indexes.json` extended for pending verification review ordering.

### Security

- Properties, verifications, rate limits and booking requests remain
  non-writable from clients; all privileged writes run through authenticated,
  role-checked callables with rate limiting and audit logs.
- `deleteMyAccount` requires a fresh sign-in (`auth_time` within 10 minutes)
  and deletes owned listings, Storage files, private profile data, verification
  records and rate-limit counters.
- Server-managed fields (`status`, `isFeatured`, `ownerVerified`,
  `publishedAt`, moderation metadata) are ignored/rejected from client input.
- Listing image uploads require active-account status and stored property
  ownership; backend re-validates every image URL.
- Broadcast notifications are admin-only, capped at 5000 recipients per run,
  rate limited to 30/hour, and audited.

## [1.0.0] — 2026-12-10

### Added

- Complete Flutter application shell with responsive Android/web layouts.
- Design system: brand palette, light/dark themes, logo, buttons, fields, OTP
  input, dropdowns, cards, badges, state views, dialogs and dashboard tiles.
- Public experience: splash/diagnostics, onboarding, privacy/terms, home,
  search with query-parameter filters, property details, unauthorized and
  not-found screens.
- Authentication: email/password registration and sign-in, password reset,
  email verification entry point, phone OTP sign-in, phone linking.
- Renter area: dashboard, favorites, bookings placeholder.
- Owner area: dashboard, properties, add-property and verification
  placeholders.
- Admin area: claim-gated dashboard, users, properties, verifications, reports,
  audit logs, settings/notifications placeholders.
- Profile and settings: editable profile, image upload, theme, language,
  notification preference, sign-out.
- Localization: 338 strings each for English and Hindi, with persisted locale.
- Firebase bootstrap with fail-closed placeholder validation and optional
  emulator wiring.
- Auth, user, property, notification, support and admin repositories with
  unavailable implementations for unconfigured/test environments.
- Firestore and Storage security rules (deny by default, custom-claim admin).
- Composite Firestore indexes for discovery and admin queries.
- Cloud Functions scaffold (TypeScript): `setAdminClaim`,
  `bootstrapFirstAdmin`, `admin_settings` audit trigger.
- Firebase project configuration (`firebase.json`), `.firebaserc.example`,
  `.env.example`.
- Generated brand launcher icons for Android and PWA icons for web.
- Tests: validators, Firebase configuration validation, route guard, property
  model/search criteria, and widget-level app/onboarding flows (33 tests).
- Documentation: project audit, architecture, Firebase setup, database schema,
  security overview and Phase 1 report.
- Project README and changelog.

### Changed

- Replaced the Flutter counter template with the real MGARH application.
- All UI imports use `package:material_ui/material_ui.dart` consistently.
- Android build reliability on Windows: disabled Kotlin incremental caches and
  Gradle build cache in `android/gradle.properties`.
- Android label changed to `MGARH`; added `INTERNET` and
  `POST_NOTIFICATIONS` permissions.
- Web metadata updated to MGARH (title, manifest, icons).

### Security

- Administrator access requires the trusted `admin` custom claim.
- Public registration cannot create administrators.
- Client writes to properties, verifications, audit logs, settings and booking
  requests are denied until Phase 2 backend workflows exist.
- Rules re-check account status on user-generated writes.
- No secrets committed; configuration is supplied via `--dart-define` or
  backend environment variables.

### Known gaps

- Real Firebase credentials, OTP testing, rules/functions deployment, App
  Check enforcement, store signing and end-to-end Firebase tests are owner
  actions. See `docs/PHASE_1_REPORT.md`.
- Live listings, bookings, chat, payments, KYC review and push delivery are
  Phase 2/3.
