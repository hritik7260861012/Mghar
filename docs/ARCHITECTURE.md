# MGARH — Architecture

This document describes the Flutter client and the free-tier Supabase backend
it talks to.

## 1. Technology

| Concern | Choice |
| --- | --- |
| UI toolkit | Flutter 3.50 / Dart 3.14 |
| Component library | `material_ui` (Material fork) used consistently across all UI files |
| Navigation | `go_router` with a central route table and redirect guard |
| State | `ChangeNotifier` controllers + `InheritedWidget` scope |
| Backend | Supabase (Auth, Postgres + RLS, Storage, Realtime) — free tier friendly |
| Backend workflows | SQL `SECURITY DEFINER` RPCs in `supabase/migrations/0001_init.sql` |
| Preferences | `shared_preferences` |
| Localization | Hand-written `AppLocalizations` contract with `en` and `hi` implementations |
| Images | `image_picker` + Supabase Storage |
| External links | `url_launcher` (no Maps SDK) |

> **Important:** every UI file imports `package:material_ui/material_ui.dart`.
> The fork redefines `MaterialApp`, `ThemeMode` and
> `GlobalMaterialLocalizations`. Mixing it with `package:flutter/material.dart`
> produces incompatible types, so the codebase uses the fork exclusively.

## 2. Directory layout

```
lib/
├── app/
│   ├── app_dependencies.dart   # composition root (production + unavailable)
│   ├── app_scope.dart          # InheritedWidget exposing dependencies
│   ├── app_settings_controller.dart
│   ├── auth_controller.dart    # session/auth gate
│   ├── mg_app.dart             # MaterialApp.router, theme, locale
│   └── router.dart             # all GoRoutes + redirect policy
├── core/
│   ├── config/app_config.dart  # compile-time --dart-define config
│   ├── constants/              # DB table + Storage bucket path contracts
│   ├── errors/                 # AppException + Supabase error mapping
│   ├── localization/           # AppLocalizations, en, hi
│   ├── navigation/             # route constants + pure RouteGuard
│   ├── services/               # Supabase bootstrap, App Check stub, messaging
│   │                           # stub, media storage, preferences
│   ├── theme/                  # colors, spacing, light/dark themes
│   └── utils/                  # validators, formatters, feedback helpers
├── data/
│   ├── datasources/            # raw Supabase queries + snake/camel mappers
│   ├── models/                 # immutable domain models (camelCase maps)
│   └── repositories/           # validation + mapping + error translation
├── features/                   # one folder per vertical feature/screen
└── shared/
    ├── layout/                 # public/auth/dashboard scaffolds
    └── widgets/                # design-system components
supabase/
└── migrations/0001_init.sql    # tables, triggers, RLS, storage policies, RPCs
```

## 3. Layers and dependency direction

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
  production and `Unavailable*` implementations are used when Supabase is not
  configured (and in widget tests).
- Models keep their historical camelCase map contract. Datasources convert rows
  with `supabase_mappers.dart` (`rowToCamel`, `mapToRow`, `rowsToCamel`) so UI
  code and model parsing stay unchanged.
- Screens depend on interfaces, which keeps them testable without a real
  project.

## 4. Composition and startup

1. `main()` initializes the Flutter binding and `SharedPreferences`.
2. `SupabaseBootstrap.initialize()` validates the `--dart-define` URL/key via
   `SupabaseConfigValidator`.
   - Empty/`REPLACE` values, malformed URLs or malformed keys return
     `SupabaseAvailability.notConfigured` **without** initializing Supabase.
   - Otherwise `Supabase.initialize(url:, publishableKey:)` runs, the cloud
     client is available through `Supabase.instance.client`, and the no-op
     App Check stub records its note.
3. `AppDependencies.production(...)` wires repositories. If the bootstrap is
   not ready, every repository becomes an `Unavailable*` implementation that
   throws a stable `authNotConfigured` application error.
4. `runApp(MgApp(dependencies))` creates the router and starts the auth
   controller.
5. When the diagnostic banner is visible, the app is in a fail-closed state —
   no fake session or data is produced.

## 5. State management

| Controller | Responsibility |
| --- | --- |
| `AuthController` | Subscribes to auth state, loads the private profile, exposes `AuthGateStatus` and the effective `UserRole` |
| `AppSettingsController` | Theme mode, locale, onboarding completion, notification preference |

Both are `ChangeNotifier`s. `AppScope` is an `InheritedWidget` that exposes the
whole `AppDependencies` object to the widget tree. The router listens to both
controllers so redirects react to sign-in/out and settings restoration.

## 6. Navigation and authorization

`lib/core/navigation/app_routes.dart` defines every route, which routes are
public, and which prefixes are protected. `RouteGuard` is a pure function:

- initializing → splash
- signed out + protected → `/login?from=...`
- signed in + auth screens → role home
- `/admin/*` requires the admin role, `/owner/*` owner, `/renter/*` renter
- wrong role → `/unauthorized`

Client guards are UX only. Supabase RLS policies, Storage policies and RPC role
checks enforce the same boundaries server-side; admin access is resolved from
the trigger-protected `profiles.role`.

## 7. Localization

`AppLocalizations` is an abstract class with string getters, a delegate and
supported locales (`en`, `hi`). The English and Hindi classes implement every
getter, so adding a string is a compile-time enforced change across both
languages. Language choice is persisted and applied through `MaterialApp.locale`.
The `intl` package is used for currency, date and number formatting.

## 8. Design system and responsive layout

- Brand palette and light/dark themes live in `core/theme`.
- Shared widgets include logo, buttons, text/password fields, dropdowns/chips,
  OTP input, state views (loading/empty/error), cards/badges/property card,
  snackbars/dialogs, dashboard tiles and page bodies.
- Breakpoints: mobile `< 600`, tablet `600–1023`, desktop `≥ 1024`,
  wide `≥ 1440`; content is capped at 1200 px and forms at 440 px.
- The public header switches to a compact app bar below 1024 px to avoid
  overflow on small windows.
- Dashboard navigation is generated per role and adapts from a rail to a
  drawer.

## 9. Error handling

- Datasources let Supabase exceptions propagate.
- Repositories translate them into `AppException` with a stable `AppErrorCode`.
- `ErrorMapper` covers Supabase Auth (`AuthException`), PostgREST/RPC
  (`PostgrestException`, including custom `MG4xx` SQLSTATEs), Storage
  (`StorageException`), timeouts and network failures.
- UI maps error codes to localized messages via `context.l10n.errorMessage`.
- Validation is centralized in `core/utils/validators.dart` and mirrored by
  RLS/RPC checks where relevant.

## 10. Backend workflows (SQL RPCs)

- `properties`, `owner_verifications`, `notifications`, `admin_audit_logs` and
  `rate_limits` are read-only or closed to clients; writes go through
  `SECURITY DEFINER` RPCs in `supabase/migrations/0001_init.sql`.
- `SupabaseRpcDataSource` is the single seam over `supabase.rpc`; repositories
  keep calling the historical camelCase workflow names (`saveProperty`,
  `deleteProperty`, `moderateProperty`, `submitOwnerVerification`,
  `reviewOwnerVerification`, `broadcastNotification`, `deleteMyAccount`) and
  the adapter maps them to snake_case Postgres functions and `p_` parameters.
- `create_my_profile` is called directly by `SupabaseUserDataSource` and
  derives the account email from `auth.users`, limiting roles to renter/owner
  and creating `profiles` + `public_profiles` atomically.
- Device tokens are stored in `devices` keyed by `(user_id, token_id)`; on the
  free tier no remote push provider is configured, and notifications are
  streamed from the `notifications` table via Supabase Realtime.
- `delete_my_account` removes the user's rows/files and writes an audit entry;
  deleting `auth.users` itself requires the service role and is documented as
  a dashboard action.
- Booking-related models and routes remain placeholders for Phase 3;
  `booking_requests` has RLS enabled with no policies (deny-all).

## 11. Testing strategy

| Layer | Test location |
| --- | --- |
| Validators | `test/core/validators_test.dart` |
| Listing draft validator | `test/core/property_validator_test.dart` |
| Supabase error mapping | `test/core/error_mapper_test.dart` |
| Supabase placeholder validation | `test/core/supabase_bootstrap_test.dart` |
| Route guard | `test/core/route_guard_test.dart` |
| Model parsing / search criteria | `test/data/property_test.dart` |
| App smoke + onboarding flow | `test/widget_test.dart` |

Widget tests inject `AppDependencies.production` with a forced not-configured
bootstrap, so they exercise the real app shell without network calls. RLS,
storage policies and RPCs are verified against a live Supabase project using
the checklist in `docs/SUPABASE_SETUP.md`.
