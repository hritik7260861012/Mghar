# MGARH

**MGARH** is a Flutter marketplace for finding and listing rooms, PGs, hostels
and flats for rent across India. It connects renters and property owners
directly — no fake listings, no fabricated users, and no embedded Maps SDK.

> **Current status:** Free-tier Supabase migration complete in the client.
> Production use requires a real Supabase project, running
> `supabase/migrations/0001_init.sql`, setting auth/email options and store
> signing. See [docs/SUPABASE_SETUP.md](docs/SUPABASE_SETUP.md).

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
  add/edit property form with multi-photo upload, owner verification document
  submission and status tracking.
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
flutter run -d chrome
```

The app runs immediately with placeholder Supabase configuration: it shows a
clear configuration banner, public pages work, and authentication is disabled.

To connect a real project, follow
[docs/SUPABASE_SETUP.md](docs/SUPABASE_SETUP.md) (create the project, run
`supabase/migrations/0001_init.sql`, disable "Confirm email" for seamless
registration, then pass credentials):

```powershell
flutter run -d chrome `
  --dart-define=MGARH_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=MGARH_SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY
```

Never commit `.env` files or the Supabase **service_role** key.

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
| `MGARH_SUPABASE_URL` | Supabase project URL (`https://<ref>.supabase.co`) |
| `MGARH_SUPABASE_ANON_KEY` | Supabase anon/publishable client key |
| `MGARH_SUPPORT_EMAIL` | Support address shown in the app |
| `MGARH_PRIVACY_POLICY_URL` | Privacy policy link |

Bootstrap the first administrator from the SQL editor after registering the
account normally:

```sql
update public.profiles set role = 'admin' where email = 'admin@example.com';
```

The account must sign out and back in to pick up the admin role.

## Verification

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
flutter build apk --debug
```

## Project structure

```
lib/
  app/          composition root, router, controllers, app shell
  core/         config, errors, localization, navigation, services, theme
  data/         models, datasources, repositories
  features/     screens grouped by vertical
  shared/       layouts and design-system widgets
test/           validators, bootstrap, error mapping, route guard, models, widget tests
supabase/       SQL migrations (tables, RLS, storage policies, RPCs)
docs/           audit, architecture, setup, schema, security, reports
```

## Documentation

- [Project audit](docs/PROJECT_AUDIT.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Supabase setup](docs/SUPABASE_SETUP.md)
- [Database schema](docs/DATABASE_SCHEMA.md)
- [Security overview](docs/SECURITY_OVERVIEW.md)
- [Phase 1 report](docs/PHASE_1_REPORT.md) (historical, pre-Supabase)
- [Phase 2 report](docs/PHASE_2_REPORT.md) (historical, pre-Supabase)

## Security

- Roles are validated in Postgres; admin access requires the protected
  `profiles.role = 'admin'` value, never a client-editable field.
- RLS policies and Storage object policies deny by default.
- Privileged workflows run through SECURITY DEFINER RPCs; server-managed columns
  are guarded by triggers and RLS.
- No secrets are committed.
- Report vulnerabilities privately to the support address rather than opening
  a public issue with exploit details.

## Phase 2 boundaries

Included: live listing CRUD (owner add/edit/delete/submit), admin listing
moderation, owner verification submission + admin review, in-app notification
delivery, admin broadcast notifications, account deletion, rate limiting and
audit logging.

Not included yet (Phase 3): bookings, chat, payments, and the `booking_requests`
table remains deny-all. iOS and production store signing also remain owner
actions.

## License

Proprietary — all rights reserved. Add a license before distributing source.
