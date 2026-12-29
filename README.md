# MGARH

**MGARH** is a Flutter marketplace for finding and listing rooms, PGs, hostels
and flats for rent across India. It connects renters and property owners
directly — no fake listings, no fabricated users, and no embedded Maps SDK.

- **Client:** Flutter (Android + responsive web) using `material_ui`,
  `go_router`, `supabase_flutter` and `shared_preferences`.
- **Backend:** Supabase free tier — Auth (email/password), Postgres + Row Level
  Security, Storage buckets and Realtime in-app notifications.
- **Privileged workflows:** SQL `SECURITY DEFINER` RPCs defined in
  [`supabase/migrations/0001_init.sql`](supabase/migrations/0001_init.sql).
- **Languages:** English (`en`) and Hindi (`hi`), compile-time synchronized.
- **Roles:** Renter, Owner, Admin.
- **No secrets in repo:** configuration is supplied via `--dart-define`.

> **Current status:** Free-tier Supabase migration complete in the client.
> Production use requires a real Supabase project, running
> `supabase/migrations/0001_init.sql`, setting auth/email options and store
> signing. See [docs/SUPABASE_SETUP.md](docs/SUPABASE_SETUP.md).

## Table of contents

- [Features](#features)
- [Tech stack](#tech-stack)
- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Configuration](#configuration)
- [Supabase setup](#supabase-setup)
- [Bootstrap the first administrator](#bootstrap-the-first-administrator)
- [Database](#database)
- [RPC workflows](#rpc-workflows)
- [Storage buckets](#storage-buckets)
- [Routes](#routes)
- [Project structure](#project-structure)
- [Architecture](#architecture)
- [Verification and tests](#verification-and-tests)
- [Security](#security)
- [Known limitations and roadmap](#known-limitations-and-roadmap)
- [Documentation](#documentation)
- [License](#license)

## Features

### Public
- Animated splash, first-run onboarding, privacy and terms pages.
- Responsive home with hero, category shortcuts, featured/latest listings.
- Search with city, category and budget filters, shareable query parameters.
- Property details with images, rent/deposit, furnishing, locality, favorite,
  share and external map links.
- Localized "Supabase is not configured" banner when credentials are placeholders.

### Accounts
- Email/password registration and sign-in.
- Email verification and password reset.
- Phone-linking UI kept for future paid SMS providers; it shows a clear
  localized error on the Supabase free tier.
- Renter and owner self-registration only — administrators cannot be created
  from the client.
- Profile viewing/editing with image upload.
- Settings: light/dark/system theme, English/Hindi, notification preference
  (in-app), sign-out, and permanent account deletion (SQL RPC with audit trail).

### Role areas
- **Renter:** dashboard, favorites, bookings placeholder.
- **Owner:** dashboard, live property list with edit/delete/submit-for-review,
  add/edit property form with multi-photo upload (max 8), owner verification
  document submission and status tracking.
- **Admin:** role-gated dashboard, users, listing moderation (approve/reject
  with reason), verification review with signed-URL document viewer, reports,
  audit logs, broadcast notifications (in-app), settings placeholder.

### Platform
- Android + responsive web.
- Supabase Auth (email/password), Postgres + RLS, Storage and Realtime
  notifications on the free tier.
- SQL `SECURITY DEFINER` RPCs replace the old backend functions: listing CRUD,
  moderation, verification workflow, account deletion, broadcast notifications,
  fixed-window rate limiting, audit logging and notification creation.
- Deny-by-default Row Level Security policies and Storage bucket policies.
- Localization in English and Hindi, kept in sync at compile time.

## Tech stack

| Concern | Choice |
| --- | --- |
| UI toolkit | Flutter 3.50 / Dart 3.14 (stable) |
| Component library | `material_ui` fork — every UI file imports `package:material_ui/material_ui.dart` |
| Navigation | `go_router` with a central route table and redirect guard |
| State | `ChangeNotifier` controllers + `InheritedWidget` scope |
| Backend | Supabase (Auth, Postgres + RLS, Storage, Realtime) — free tier friendly |
| Backend workflows | SQL `SECURITY DEFINER` RPCs in `supabase/migrations/0001_init.sql` |
| Preferences | `shared_preferences` |
| Localization | Hand-written `AppLocalizations` contract with `en` and `hi` implementations |
| Images | `image_picker` + Supabase Storage |
| External links | `url_launcher` (no Maps SDK) |
| Formatting | `intl` |

> **Important:** every UI file imports `package:material_ui/material_ui.dart`.
> The fork redefines `MaterialApp`, `ThemeMode` and
> `GlobalMaterialLocalizations`. Mixing it with `package:flutter/material.dart`
> produces incompatible types, so the codebase uses the fork exclusively.

## Requirements

| Tool | Version |
| --- | --- |
| Flutter | 3.50.1+ (stable) |
| Dart | 3.14+ |
| Android Studio | For Android SDK/JBR |
| Supabase project | Free tier is sufficient |

## Quick start

```powershell
flutter pub get
.\tool\run_app.ps1 -Device chrome
```

Without credentials the app still starts: public pages work, the setup banner
explains why sign-in is disabled, and no fake data or session is produced.

### Connect a real Supabase project (recommended: `.env` + helper scripts)

Flutter reads `--dart-define` values at **compile time**; running
`flutter run -d chrome` without them silently compiles with empty config and
shows the "Supabase is not configured" banner. To make configuration persistent:

1. Copy `.env.example` to `.env` (`.env` is gitignored) and fill in your
   project URL and **public anon/publishable key** from Supabase
   **Project Settings > API**.
2. Run the database migration once in the Supabase SQL editor:
   [`supabase/migrations/0001_init.sql`](supabase/migrations/0001_init.sql)
   (see [docs/SUPABASE_SETUP.md](docs/SUPABASE_SETUP.md)).
3. Launch/build with the helper scripts, which validate `.env` and pass every
   value as `--dart-define`:

```powershell
.\tool\run_app.ps1 -Device chrome
.\tool\run_app.ps1 -Device android
.\tool\build_app.ps1 -Target web -Mode release
.\tool\build_app.ps1 -Target apk -Mode debug
.\tool\build_app.ps1 -Target apk -Mode release
.\tool\verify_supabase.ps1   # read-only connectivity check
```

If PowerShell blocks scripts, run with
`powershell -ExecutionPolicy Bypass -File tool\run_app.ps1 -Device chrome`.

You can still pass the values explicitly instead of using `.env`:

```powershell
flutter run -d chrome `
  --dart-define=MGARH_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=MGARH_SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY
```

Or use Flutter's file flag:
`flutter run -d chrome --dart-define-from-file=.env`.

Never commit `.env` files or the Supabase **service_role** key.

### Android on Windows

`JAVA_HOME` may need to be set explicitly:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
flutter build apk --debug
```

## Configuration

Client values are compile-time `--dart-define`s (see `.env.example`):

| Variable | Purpose | Default |
| --- | --- | --- |
| `MGARH_SUPABASE_URL` | Supabase project URL (`https://<ref>.supabase.co`) | empty (fail closed) |
| `MGARH_SUPABASE_ANON_KEY` | Supabase anon/publishable client key (`sb_publishable_...` or JWT anon key) | empty (fail closed) |
| `MGARH_SUPPORT_EMAIL` | Support address shown in the app | `support@mgarh.in` |
| `MGARH_PRIVACY_POLICY_URL` | Privacy policy link | empty |

Bootstrap validates the URL/key before initializing Supabase. Empty, `REPLACE`
placeholder, malformed URLs or malformed keys fail closed with
`SupabaseAvailability.notConfigured`, wire `Unavailable*` repositories and show
a localized banner — no fake session or data is ever produced.

## Supabase setup

1. Create a free project at <https://supabase.com/dashboard> and copy the
   Project URL and anon/publishable key.
2. Enable **Authentication > Providers > Email** and **disable "Confirm email"**
   for the seamless free registration flow. Set the Site URL and add your web
   origin under **Authentication > URL Configuration** for password-reset links.
3. Run [`supabase/migrations/0001_init.sql`](supabase/migrations/0001_init.sql)
   in the SQL Editor (or `supabase db push`). It creates all tables, triggers,
   RLS policies, Storage buckets/policies and RPCs. The migration is safe to
   re-run: it uses `if not exists`, `create or replace` and upserts and never
   drops tables or existing rows. Verify with the read-only
   [`supabase/verify_setup.sql`](supabase/verify_setup.sql).
4. Put the URL/key in `.env` and run via `tool/run_app.ps1` (or pass the
   `--dart-define` flags directly). A missing flag is the usual reason the
   configuration banner appears. Startup logs a sanitized
   `[MGARH] Supabase not configured: ...` reason in the console without
   printing the key.

Free-tier notes:
- Phone OTP / SMS is unavailable (no paid SMS provider); phone screens show a
  clear localized error.
- Remote push (FCM/APNs) is not used; notifications are in-app via Supabase
  Realtime. The `SupabaseMessagingService` stub keeps the preference toggle
  working as in-app only.
- Free projects may pause after ~1 week of inactivity; resume from the
  dashboard.
- Storage is 1 GB shared across profile, listing and verification media;
  database is 500 MB.

## Bootstrap the first administrator

Public registration only permits `renter` or `owner`. Register the account
normally, then promote it from the SQL editor/dashboard:

```sql
update public.profiles set role = 'admin' where email = 'admin@example.com';
```

The account must sign out and back in to pick up the admin role. Admin writes
are audited and `profiles.role` is trigger-protected from client changes.

## Database

Source of truth: [`supabase/migrations/0001_init.sql`](supabase/migrations/0001_init.sql).
Full details in [docs/DATABASE_SCHEMA.md](docs/DATABASE_SCHEMA.md).

| Table | Purpose |
| --- | --- |
| `profiles` | Private account row keyed by `auth.users.id`; role, status, language, phone |
| `public_profiles` | Public display name, role, city, image, verified flag (no email/phone) |
| `properties` | Listings: title, description, category, location, rent, deposit, furnishing, images, status, moderation metadata |
| `favorites` | Saved listings with snapshot fields, per user |
| `owner_verifications` | Private KYC record with document paths and review fields |
| `property_reports` | Listing abuse reports submitted by active users |
| `support_requests` | Support tickets |
| `notifications` | Per-user in-app inbox (Realtime enabled) |
| `devices` | Device tokens for future push providers |
| `admin_audit_logs` | Immutable admin/account action trail |
| `admin_settings` | Key/value configuration, admin-readable only |
| `rate_limits` | RPC fixed-window counters (deny-all to clients) |
| `booking_requests` | Reserved for Phase 3 (RLS deny-all) |

All tables have Row Level Security enabled and deny by default. Client writes
to `properties`, `owner_verifications`, `notifications` inserts/deletes,
`admin_audit_logs`, `admin_settings`, `rate_limits` and `booking_requests` are
denied; privileged writes go through RPCs. Column-protection triggers guard
server-managed fields (`profiles.role`, `account_status`, `email`,
`public_profiles.role`, `is_owner_verified`, `notifications` read-only fields,
etc.).

## RPC workflows

All privileged writes are SQL `SECURITY DEFINER` functions with auth/role
checks, input validation, rate limiting, audit logging and notifications:

| RPC | Access | Purpose |
| --- | --- | --- |
| `create_my_profile` | signed-in | Create `profiles` + `public_profiles` atomically (renter/owner only) |
| `save_property` | active owner | Create/update own listing; resets moderation fields; validates images |
| `delete_property` | active owner | Delete own listing + image objects |
| `moderate_property` | admin | Approve/reject pending listings; audit + notify owner |
| `submit_owner_verification` | active owner | Submit/resubmit 1–5 private verification docs; rate limited |
| `review_owner_verification` | admin | Approve/reject pending verification; syncs verified flags; audit + notify |
| `delete_my_account` | signed-in, recent login | Delete profile data, listings, files and related rows; audit |
| `broadcast_notification` | admin | In-app notification to active users (max 5000); audit |

Rate limits (fixed window, SQLSTATE `MG429` mapped to `rateLimited`):
`property_write` 60/hour, `verification_submit` 10/hour, `account_delete`
5/hour, `admin_action` 600/hour, `admin_broadcast` 30/hour.

Custom SQLSTATEs: `MG429` rate limited, `MG412` precondition failed, `MG410`
recent login required, `MG409` conflict, `MG404` not found, `MG403` permission
denied, `MG400` invalid input, `MG401` session invalid. These map to localized
`AppErrorCode`s through `ErrorMapper`.

## Storage buckets

| Bucket | Public | Max size | Allowed types | Path |
| --- | --- | --- | --- | --- |
| `profile-images` | yes | 5 MB | `image/jpeg`, `image/png`, `image/webp` | `{uid}/profile/{file}` |
| `property-images` | yes | 5 MB | `image/jpeg`, `image/png`, `image/webp` | `{propertyId}/images/{file}` |
| `verification-documents` | **no** | 10 MB | `application/pdf`, `image/jpeg`, `image/png`, `image/webp` | `{uid}/{file}` |

Verification documents are never public; admins view them through short-lived
signed URLs. RPCs re-validate image URLs and document paths and ownership.

## Routes

Defined in `lib/core/navigation/app_routes.dart` and wired in `lib/app/router.dart`.

| Area | Routes |
| --- | --- |
| Public | `/splash`, `/onboarding`, `/`, `/search`, `/property/:propertyId`, `/login`, `/register`, `/forgot-password`, `/otp`, `/help`, `/legal/privacy`, `/legal/terms`, `/unauthorized`, `/not-found` |
| Renter | `/renter`, `/renter/favorites`, `/renter/bookings` |
| Owner | `/owner`, `/owner/properties`, `/owner/properties/add`, `/owner/properties/:propertyId/edit`, `/owner/bookings`, `/owner/verification` |
| Admin | `/admin`, `/admin/users`, `/admin/properties`, `/admin/verifications`, `/admin/reports`, `/admin/notifications`, `/admin/audit-logs`, `/admin/settings` |
| Shared account | `/profile`, `/profile/edit`, `/settings`, `/language`, `/notifications`, `/link-phone` |

`RouteGuard` enforces: initializing → splash; signed out + protected →
`/login?from=...`; signed in + auth screens → role home; `/admin/*` requires
admin, `/owner/*` owner, `/renter/*` renter; wrong role → `/unauthorized`.
Client guards are UX only; RLS/Storage policies/RPCs enforce the real boundary.

## Project structure

```
lib/
  app/          composition root, router, controllers, app shell
  core/         config, constants, errors, localization, navigation, services, theme, utils
  data/         models, datasources (Supabase queries + mappers), repositories
  features/     screens grouped by vertical feature
  shared/       layouts (public/auth/dashboard) and design-system widgets
test/           validators, bootstrap, error mapping, route guard, models, widget tests
supabase/       SQL migrations (tables, RLS, storage policies, RPCs)
docs/           audit, architecture, setup, schema, security, reports
tool/           helper scripts (icon generation)
web/            web app metadata, manifest and icons
android/        Android project (Gradle)
```

Layers and dependency direction:

```
features (UI)
   │  reads via AppScope / context.deps
   ▼
repositories (business rules, validation, error mapping)
   │
   ▼
datasources (Supabase SDK calls, snake_case ↔ camelCase mapping)
   │
   ▼
Supabase (Auth / Postgres + RLS / Storage / Realtime / RPCs)
```

- Widgets never call the Supabase SDK directly.
- Repositories are interfaces; `Supabase*` implementations are used in
  production and `Unavailable*` implementations when Supabase is not configured
  (and in widget tests).
- Models keep their historical camelCase map contract; datasources convert rows
  with `supabase_mappers.dart` (`rowToCamel`, `mapToRow`, `rowsToCamel`).
- `SupabaseRpcDataSource` is the single seam over `supabase.rpc`; repositories
  keep historical camelCase workflow names and the adapter maps them to
  snake_case Postgres functions and `p_` parameters.
- Controllers: `AuthController` (session/auth gate, profile, role) and
  `AppSettingsController` (theme, locale, onboarding, notification preference).
- Localization: `AppLocalizations` abstract contract with `en`/`hi`
  implementations; adding a string forces both languages to be updated.
- Responsive breakpoints: mobile `< 600`, tablet `600–1023`, desktop `≥ 1024`,
  wide `≥ 1440`; content capped at 1200 px, forms at 440 px.
- Startup fails closed: `SupabaseBootstrap.initialize()` validates config;
  on failure every repository is an `Unavailable*` implementation and the app
  shows the setup banner.

## Verification and tests

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release --dart-define=MGARH_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co --dart-define=MGARH_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
flutter build apk --debug --dart-define=MGARH_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co --dart-define=MGARH_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

`--dart-define` values are baked into each build. Release builds and APKs must
be rebuilt with the same flags (or via `tool/build_app.ps1`) — a build produced
without them will show the setup banner. Android debug/release builds need the
`JAVA_HOME` line above on Windows; the helper scripts do not set it
automatically.

Test coverage (58 tests across 8 files under `test/`):

| Layer | Test file |
| --- | --- |
| Validators | `test/core/validators_test.dart` |
| Listing draft validator | `test/core/property_validator_test.dart` |
| Supabase error mapping | `test/core/error_mapper_test.dart` |
| Supabase placeholder validation | `test/core/supabase_bootstrap_test.dart` |
| Route guard | `test/core/route_guard_test.dart` |
| Auth repository | `test/data/auth_repository_test.dart` |
| Model parsing / search criteria | `test/data/property_test.dart` |
| App smoke + onboarding flow | `test/widget_test.dart` |

Widget tests inject `AppDependencies.production` with a forced not-configured
bootstrap, so they exercise the real app shell without network calls. RLS,
storage policies and RPCs are verified against a live Supabase project using
the checklist in [docs/SUPABASE_SETUP.md](docs/SUPABASE_SETUP.md).

## Security

- Roles are validated in Postgres; admin access requires the protected
  `profiles.role = 'admin'` value, never a client-editable field.
- RLS policies and Storage object policies deny by default; table grants are
  explicit.
- Privileged workflows run through `SECURITY DEFINER` RPCs; server-managed
  columns are guarded by triggers and RLS; internal helpers have `EXECUTE`
  revoked from client roles.
- Fixed-window rate limiting and `admin_audit_logs` audit trail in SQL.
- Public profiles never contain email or phone; verification documents are
  private; no Aadhaar/PAN/bank/payment data is collected.
- All Supabase traffic uses TLS/HTTPS; no Maps SDK is embedded.
- Android manifest requests only `INTERNET` and `POST_NOTIFICATIONS`.
- No secrets are committed. Only the public anon/publishable key is shipped;
  the **service_role** key and database password stay server-side/dashboard.
- Bootstrap fails closed when credentials are missing or placeholder.
- Report vulnerabilities privately to the support address rather than opening
  a public issue with exploit details.

Full details: [docs/SECURITY_OVERVIEW.md](docs/SECURITY_OVERVIEW.md).

## Known limitations and roadmap

**Included (Phase 2 + Supabase migration):** live listing CRUD (owner
add/edit/delete/submit), admin listing moderation, owner verification
submission + admin review, in-app notification delivery via Realtime, admin
broadcast notifications, account deletion, rate limiting and audit logging.

**Not included yet (Phase 3):** bookings, chat and payments.
`booking_requests` remains deny-all; renter/owner booking screens are clearly
labelled placeholders.

**Owner actions / manual steps:**
- Apply `supabase/migrations/0001_init.sql` to the production project.
- Configure email auth and "Confirm email" to match the desired flow.
- Promote the first admin via SQL and sign out/in.
- Enable store signing; iOS builds are not targeted yet.
- Account deletion removes all MGARH data and stored object rows, but deleting
  the `auth.users` login itself requires the service role — remove it from
  **Authentication > Users** in the dashboard if you want to free the email.
- Free-text search is applied client-side over the fetched page; move to a
  dedicated search index as the catalogue grows.
- Phone OTP and remote push require paid providers and are intentionally
  disabled on the free tier.
- End-to-end verification against a real Supabase project must follow the
  setup checklist (no live-project tests run locally).

## Documentation

- [Project audit](docs/PROJECT_AUDIT.md) (historical, pre-Supabase)
- [Architecture](docs/ARCHITECTURE.md)
- [Supabase setup](docs/SUPABASE_SETUP.md)
- [Database schema](docs/DATABASE_SCHEMA.md)
- [Security overview](docs/SECURITY_OVERVIEW.md)
- [Phase 1 report](docs/PHASE_1_REPORT.md) (historical, pre-Supabase)
- [Phase 2 report](docs/PHASE_2_REPORT.md) (historical, pre-Supabase)
- [Changelog](CHANGELOG.md)

## License

Proprietary — all rights reserved. Add a license before distributing source.
