# MGARH — Architecture

This document describes how the Phase 1 Flutter client is organized, how data
flows, and where Phase 2 features plug in.

## 1. Technology

| Concern | Choice |
| --- | --- |
| UI toolkit | Flutter 3.50 / Dart 3.14 |
| Component library | `material_ui` (Material fork) used consistently across all UI files |
| Navigation | `go_router` with a central route table and redirect guard |
| State | `ChangeNotifier` controllers + `InheritedWidget` scope |
| Backend | Firebase Auth, Cloud Firestore, Cloud Storage, FCM, App Check |
| Backend functions | TypeScript Cloud Functions (callable claim management, audit triggers) |
| Preferences | `shared_preferences` |
| Localization | Hand-written `AppLocalizations` contract with `en` and `hi` implementations |
| Images | `image_picker` + Firebase Storage |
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
│   ├── constants/              # Firestore + Storage path contracts
│   ├── errors/                 # AppException + platform error mapping
│   ├── localization/           # AppLocalizations, en, hi
│   ├── navigation/             # route constants + pure RouteGuard
│   ├── services/               # Firebase bootstrap, App Check, messaging,
│   │                           # media storage, preferences
│   ├── theme/                  # colors, spacing, light/dark themes
│   └── utils/                  # validators, formatters, feedback helpers
├── data/
│   ├── datasources/            # raw Firebase access
│   ├── models/                 # immutable domain models
│   └── repositories/           # validation + mapping + error translation
├── features/                   # one folder per vertical feature/screen
└── shared/
    ├── layout/                 # public/auth/dashboard scaffolds
    └── widgets/                # design-system components
```

## 3. Layers and dependency direction

```
features (UI)
   │  reads via AppScope / context.deps
   ▼
repositories (business rules, validation, error mapping)
   │
   ▼
datasources (Firebase SDK calls)
   │
   ▼
Firebase (Auth / Firestore / Storage / FCM / App Check)
```

- Widgets never call the Firebase SDK directly.
- Repositories are interfaces; `Firebase*` implementations are used in
  production and `Unavailable*` implementations are used when Firebase is not
  configured (and in widget tests).
- Screens depend on interfaces, which keeps them testable without a real
  project.

## 4. Composition and startup

1. `main()` initializes the Flutter binding and `SharedPreferences`.
2. `FirebaseBootstrap.initialize()` validates `DefaultFirebaseOptions`.
   - Empty/`REPLACE` values or a placeholder project id return
     `FirebaseAvailability.notConfigured` **without** initializing Firebase.
   - Otherwise Firebase Core/Auth/Firestore/Storage/Messaging/App Check are
     initialized, and emulators are wired when configured.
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

Client guards are UX only. Firestore and Storage rules enforce the same
boundaries server-side; the admin role additionally requires a trusted custom
claim.

## 7. Localization

`AppLocalizations` is an abstract class with 338 string getters, a delegate and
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

- Datasources let platform exceptions propagate.
- Repositories translate them into `AppException` with a stable `AppErrorCode`.
- `ErrorMapper` covers Firebase Auth, Firestore, Storage and Core failures,
  including rate limiting, network, permission and configuration errors.
- UI maps error codes to localized messages via `context.l10n.errorMessage`.
- Validation is centralized in `core/utils/validators.dart` and mirrored by
  rules where relevant.

## 10. Phase 2 backend workflows

- `properties` stays read-only for clients. Owner create/edit/delete and admin
  moderation run through trusted callables (`saveProperty`, `deleteProperty`,
  `moderateProperty` in `functions/src/properties.ts`).
- `owner_verifications` is written by `submitOwnerVerification` /
  `reviewOwnerVerification`; `admin_audit_logs` is backend-written.
- `CallableDataSource` is the single seam over `cloud_functions`; repositories
  call it and map errors through `ErrorMapper`.
- FCM device tokens are stored at `users/{uid}/devices/{tokenId}` (raw token in
  the `token` field) and delivered to by backend helpers.
- `deleteMyAccount` and `broadcastNotification` live in
  `functions/src/account.ts` and `functions/src/notifications.ts`.
- Booking-related models and routes remain placeholders for Phase 3;
  `booking_requests` rules stay deny-all.

## 11. Testing strategy

| Layer | Test location |
| --- | --- |
| Validators | `test/core/validators_test.dart` |
| Listing draft validator | `test/core/property_validator_test.dart` |
| Cloud Functions error mapping | `test/core/error_mapper_test.dart` |
| Firebase placeholder validation | `test/core/firebase_bootstrap_test.dart` |
| Route guard | `test/core/route_guard_test.dart` |
| Model parsing / search criteria | `test/data/property_test.dart` |
| App smoke + onboarding flow | `test/widget_test.dart` |
| Firestore + Storage rules (emulator) | `functions/test/rules.test.mjs` |

Widget tests inject `AppDependencies.production` with a forced not-configured
bootstrap, so they exercise the real app shell without network calls.
