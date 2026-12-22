# MGARH

**MGARH** is a Flutter marketplace for finding and listing rooms, PGs, hostels
and flats for rent across India. It connects renters and property owners
directly — no fake listings, no fabricated users, and no embedded Maps SDK.

Phase 2 adds the live marketplace workflows on top of that foundation: owner
listing CRUD with photo uploads, admin moderation, owner verification/KYC
review, backend push-notification delivery, account deletion and
emulator-backed rules tests.

> **Current status:** Phase 2 — TESTING COMPLETE – OWNER ACTIONS PENDING.
> Production use still requires a real Firebase project, service enablement,
> rules and functions deployment, OTP testing and store signing. See
> [docs/PHASE_2_REPORT.md](docs/PHASE_2_REPORT.md) and
> [docs/PHASE_1_REPORT.md](docs/PHASE_1_REPORT.md).

## Features

### Public
- Animated splash, first-run onboarding, privacy and terms pages.
- Responsive home with hero, category shortcuts, featured/latest listings.
- Search with city, category and budget filters, shareable query parameters.
- Property details with images, rent/deposit, furnishing, locality, favorite,
  share and external map links.
- Localized “Firebase not configured” banner when credentials are placeholders.

### Accounts
- Email/password registration and sign-in.
- Email verification and password reset.
- Phone OTP sign-in and phone linking.
- Renter and owner self-registration only — administrators cannot be created
  from the client.
- Profile viewing/editing with image upload.
- Settings: light/dark/system theme, English/Hindi, notification preference,
  sign-out, and permanent account deletion (server workflow with audit trail).

### Role areas
- **Renter:** dashboard, favorites, bookings placeholder.
- **Owner:** dashboard, live property list with edit/delete/submit-for-review,
  add/edit property form with multi-photo upload, owner verification document
  submission and status tracking.
- **Admin:** claim-gated dashboard, users, listing moderation
  (approve/reject with reason), verification review with document viewer,
  reports, audit logs, broadcast notifications (in-app + FCM), settings
  placeholder.

### Platform
- Android + responsive web.
- Cloud Functions callables (`asia-south1`): listing CRUD, moderation,
  verification workflow, account deletion, broadcast notifications, fixed-window
  rate limiting, audit logging and FCM delivery.
- Firebase Auth, Firestore, Storage, Cloud Functions, FCM and App Check.
- Deny-by-default Firestore and Storage rules with cross-service ownership
  checks for listing images.
- Emulator rules tests for Firestore + Storage (`functions/test`).
- Branded vector logo and generated launcher/PWA icons.

## Requirements

| Tool | Version |
| --- | --- |
| Flutter | 3.50.1+ (stable) |
| Dart | 3.14+ |
| Node.js | 20+ (Functions only) |
| Firebase CLI | Latest |
| Android Studio | For Android SDK/JBR |

## Quick start

```powershell
flutter pub get
flutter run -d chrome
```

The app runs immediately with placeholder Firebase options: it shows a clear
configuration banner, public pages work, and authentication is disabled.

To connect a real project:

```powershell
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id> --platforms=android,web
```

Then follow [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md). Never commit
`google-services.json`, service accounts or `.env` files.

### Android on Windows

`JAVA_HOME` may need to be set explicitly:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
flutter build apk --debug
```

## Configuration

Client values are compile-time `--dart-define`s (see `.env.example`):

| Variable | Purpose |
| --- | --- |
| `MGARH_SUPPORT_EMAIL` | Support address shown in the app |
| `MGARH_PRIVACY_POLICY_URL` | Privacy policy link |
| `MGARH_APPCHECK_WEB_SITE_KEY` | App Check reCAPTCHA v3 site key |
| `MGARH_FCM_WEB_VAPID_KEY` | Web push VAPID key |
| `MGARH_USE_FIREBASE_EMULATOR` | Route traffic to local emulators |
| `MGARH_EMULATOR_HOST` | Emulator host (default `127.0.0.1`) |
| `MGARH_FIRESTORE_EMULATOR_PORT` | Firestore emulator port (8080) |
| `MGARH_AUTH_EMULATOR_PORT` | Auth emulator port (9099) |
| `MGARH_STORAGE_EMULATOR_PORT` | Storage emulator port (9199) |
| `MGARH_FUNCTIONS_EMULATOR_PORT` | Functions emulator port (5001) |
| `MGARH_FUNCTIONS_REGION` | Cloud Functions region (default `asia-south1`) |

Example:

```powershell
flutter run -d chrome `
  --dart-define=MGARH_APPCHECK_WEB_SITE_KEY=<key> `
  --dart-define=MGARH_FCM_WEB_VAPID_KEY=<key>
```

Server-side values (`MGARH_BOOTSTRAP_ADMIN_EMAIL`) live in `functions/.env`,
which is gitignored.

## Verification

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
flutter build apk --debug
```

Functions and rules tests:

```powershell
cd functions
npm install
npm run build
npm run test:rules   # Firestore + Storage emulator rules tests (17)
```

On Windows the Firestore emulator needs Java; set
`$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'` and add its
`bin` folder to `PATH` before running `npm run test:rules`.

## Project structure

```
lib/
  app/          composition root, router, controllers, app shell
  core/         config, errors, localization, navigation, services, theme
  data/         models, datasources, repositories
  features/     screens grouped by vertical
  shared/       layouts and design-system widgets
test/           validators, bootstrap, route guard, models, widget tests
functions/      TypeScript Cloud Functions + emulator rules tests
docs/           audit, architecture, setup, schema, security, reports
```

## Documentation

- [Project audit](docs/PROJECT_AUDIT.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Firebase setup](docs/FIREBASE_SETUP.md)
- [Database schema](docs/DATABASE_SCHEMA.md)
- [Security overview](docs/SECURITY_OVERVIEW.md)
- [Phase 1 report](docs/PHASE_1_REPORT.md)
- [Phase 2 report](docs/PHASE_2_REPORT.md)

## Security

- Roles are validated server-side; admin access requires a trusted custom
  claim, never a client-editable field.
- Firestore/Storage rules deny by default.
- No secrets are committed.
- Report vulnerabilities privately to the support address rather than opening
  a public issue with exploit details.

## Phase 2 boundaries

Included in Phase 2: live listing CRUD (owner add/edit/delete/submit), admin
listing moderation, owner verification submission + admin review, FCM push
delivery, admin broadcast notifications, account deletion, backend rate
limiting and emulator rules tests.

Not included yet (Phase 3): bookings, chat, payments, and the `booking_requests`
rules remain deny-all. iOS and production store signing also remain owner
actions.

## License

Proprietary — all rights reserved. Add a license before distributing source.
