# MGARH - Supabase Setup (Free Tier)

This guide takes MGARH from placeholder configuration to a working **Supabase
free-tier** backend. Until valid credentials are supplied the app shows a
localized "Supabase is not configured" banner and disables sign-in while public
pages keep working.

> Never commit real `.env` files, service-role keys or database passwords.
> The anon/publishable key is a public client identifier protected by Row Level
> Security (RLS), but the **service_role** key bypasses RLS and must stay
> server-side only.

## 0. Free-tier limits to keep in mind

| Resource | Free tier |
| --- | --- |
| Database | 500 MB |
| Storage | 1 GB (profile, listing and verification media share this) |
| Auth | Email/password unlimited enough for a pilot; email sending is rate-limited |
| Edge Functions / push | Not required: all privileged workflows are SQL RPCs |
| Phone OTP / SMS | Requires a paid SMS provider; phone auth is disabled in this app |
| Remote push | Not used on free tier; notifications are in-app via Realtime |
| Project pause | Free projects may pause after ~1 week without activity; resume from the dashboard |

## 1. Create the Supabase project

1. Open <https://supabase.com/dashboard> and create a free project.
2. Wait for provisioning to finish, then copy the **Project URL** and the
   **anon / publishable key** from **Project Settings > API**.
3. (Recommended) Pick the region closest to your users (for India: Mumbai /
   Singapore).

## 2. Configure email authentication

1. Go to **Authentication > Providers > Email** and make sure **Email** is
   enabled.
2. **Disable "Confirm email"** for a seamless free registration flow. With
   "Confirm email" on, Supabase returns no session on sign-up, so the profile
   creation RPC cannot run and the app shows a localized "verify your email"
   error. Keep it disabled for the current client flow.
3. Under **Authentication > URL Configuration**, set the Site URL and add your
   web origin plus the password-reset URLs to **Redirect URLs**:
   - Local web: `http://localhost:8765/#/reset-password` (use the port you serve
     the web build from; the `#` keeps Flutter's hash router working without
     server rewrites)
   - Production web: `https://YOUR_DOMAIN/#/reset-password`
   - Android app: `mgarh://auth/reset-password`

   The app sends these as `redirectTo` when requesting a password reset. On web
   the link opens the "Set a new password" screen; on Android it returns to the
   app through the `mgarh` URL scheme and the same screen. Open the reset link in
   the same browser/app where it was requested because the PKCE verifier is
   stored locally.
4. Phone OTP is intentionally unavailable on the free tier. Email + password is
   the supported sign-in method; phone-linking screens show a clear error.

## 3. Run the database migration

Open **SQL Editor** in the Supabase dashboard, paste the full contents of
[`supabase/migrations/0001_init.sql`](../supabase/migrations/0001_init.sql) and
run it once. It creates:

- every table (`profiles`, `public_profiles`, `properties`, `favorites`,
  `owner_verifications`, `property_reports`, `support_requests`,
  `notifications`, `devices`, `admin_audit_logs`, `admin_settings`,
  `rate_limits`, `booking_requests`) with constraints and `updated_at`
  triggers;
- Row Level Security policies mirroring the old Firebase rules (deny by
  default);
- the three Storage buckets (`profile-images` public, `property-images` public,
  `verification-documents` private) and their object policies;
- `SECURITY DEFINER` RPCs replacing the old Cloud Functions:
  `create_my_profile`, `save_property`, `delete_property`, `moderate_property`,
  `submit_owner_verification`, `review_owner_verification`,
  `delete_my_account`, `broadcast_notification`;
- revoke/grant rules so only `authenticated` clients can call those RPCs and
  internal helpers stay private.

If you use the Supabase CLI instead, run `supabase db push` from the repo root.

The migration is safe to re-run and never drops tables or existing rows
(`create table if not exists`, `create or replace function`,
`drop policy/trigger if exists` before recreating, bucket upsert). Do not reset
the project or delete data to "fix" setup issues. After applying it, run the
read-only [`supabase/verify_setup.sql`](../supabase/verify_setup.sql) in the SQL
editor to confirm all tables, RLS policies, RPCs, Storage buckets and Realtime
publication entries exist.

## 4. Configure and run the app

> **Important:** Flutter reads `MGARH_SUPABASE_URL` and
> `MGARH_SUPABASE_ANON_KEY` at compile time via `String.fromEnvironment`.
> Running `flutter run` or `flutter build` **without** `--dart-define` compiles
> with empty values, so the app fails closed with
> "Supabase is not configured. Sign-in and data features are disabled." This is
> the most common cause of the warning — not an invalid Supabase project.

### Recommended: `.env` + helper scripts (nothing silently lost)

Copy `.env.example` to `.env` (gitignored) and fill in the real values:

```
MGARH_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
MGARH_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

Then use the helper scripts, which validate `.env` (reject empty/placeholder
values and secret keys) and pass every value as `--dart-define`:

```powershell
flutter pub get
.\tool\run_app.ps1 -Device chrome
.\tool\run_app.ps1 -Device android
.\tool\build_app.ps1 -Target web -Mode release
.\tool\build_app.ps1 -Target apk -Mode debug
.\tool\build_app.ps1 -Target apk -Mode release
.\tool\verify_supabase.ps1   # read-only connectivity check
```

Process environment variables (`MGARH_SUPABASE_URL`, ...) override `.env`
values. If PowerShell blocks scripts, use
`powershell -ExecutionPolicy Bypass -File tool\run_app.ps1 -Device chrome`.
When launching from Android Studio or VS Code instead of the helper scripts,
add `--dart-define-from-file=.env` to the run configuration's additional
arguments (the helper scripts remain the recommended path because they also
validate and reject secret keys/placeholders).

### Manual commands

Web debug:

```powershell
flutter run -d chrome `
  --dart-define=MGARH_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=MGARH_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

Android debug:

```powershell
flutter run -d android `
  --dart-define=MGARH_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=MGARH_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

Android debug/release APK and web release builds must repeat the same defines
(otherwise the built artifact has no config):

```powershell
flutter build apk --debug `
  --dart-define=MGARH_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=MGARH_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY

flutter build apk --release `
  --dart-define=MGARH_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=MGARH_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY

flutter build web --release `
  --dart-define=MGARH_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=MGARH_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

You can also pass a file with `--dart-define-from-file=.env`.

The validator accepts `https://*.supabase.co` URLs and either an
`sb_publishable_...` key or a JWT-shaped anon key. Empty, placeholder
(`REPLACE`, `YOUR_PROJECT`, `<...>`) values, secret keys (`sb_secret_` /
`service_role`) and malformed values fail closed with
`SupabaseAvailability.notConfigured`. Startup logs a sanitized
`[MGARH] Supabase not configured: <reason>` line (never the key) and success as
`[MGARH] Supabase initialized (host: ...)`. Initialization is idempotent and
runs once before `AppDependencies` and auth controllers are created.

On Windows Android builds, set `JAVA_HOME` first if needed:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
```

## 5. Bootstrap the first administrator

Public registration only allows `renter` or `owner`; the `admin` role can only
be granted from the dashboard / SQL editor:

```sql
update public.profiles
set role = 'admin'
where email = 'admin@example.com';
```

The account must register normally first and then sign out and sign back in so
the app picks up the admin role. From then on, admins moderate listings,
review verifications, view audit logs and send broadcasts from the app without
any server deployment.

## 6. Storage buckets

The migration creates and configures all buckets. If you ever recreate one
manually, match these settings:

| Bucket | Public | Max file size | Allowed types | Path |
| --- | --- | --- | --- | --- |
| `profile-images` | yes | 5 MB | `image/jpeg`, `image/png`, `image/webp` | `{uid}/profile/{file}` |
| `property-images` | yes | 5 MB | `image/jpeg`, `image/png`, `image/webp` | `{propertyId}/images/{file}` |
| `verification-documents` | **no** | 10 MB | `application/pdf`, `image/jpeg`, `image/png`, `image/webp` | `{uid}/{file}` |

Verification documents are never exposed publicly; admins view them through
short-lived signed URLs generated by the app.

## 7. Realtime notifications

The migration adds `profiles`, `public_profiles`, `properties`, `favorites`,
`notifications`, `owner_verifications` and `devices` to the
`supabase_realtime` publication when it exists. Broadcasts and moderation
actions insert rows into `notifications`, which the app streams with RLS
enforced. Remote push (FCM/APNs) is not delivered on the free tier; the
`SupabaseMessagingService` stub keeps the notification preference toggle
working as in-app only.

## 8. Free-tier design notes and limitations

- **Email confirmation:** disabled in step 2 for seamless sign-up. Enabling it
  makes new sign-ups stop with the localized `authEmailNotVerified` error until
  the client onboarding flow is extended to create the profile after the email
  confirmation callback.
- **Phone OTP:** Supabase free tier does not include SMS; the corresponding
  methods return a stable "phone verification unavailable" error instead of
  crashing.
- **Account deletion:** `delete_my_account` removes all MGARH data (profile,
  public profile, owned listings, favorites, notifications, devices, files and
  audit entry) and requires a recent sign-in (10 minutes). Deleting the
  `auth.users` row requires the service role, which must not ship in the app;
  remove the login from **Authentication > Users** if you also want to free the
  email for re-registration. The client signs out after the RPC.
- **Storage cleanup in RPCs:** deleting listings/accounts removes rows from
  `storage.objects`. The Storage API may keep orphaned bytes until its own
  cleanup runs; this keeps the workflow free-tier friendly without a server.
- **Broadcast:** delivers in-app notifications to up to 5000 active users per
  call; `delivered` equals `recipients` and `failed` is `0` because there is no
  paid push provider.
- **Rate limits:** enforced in SQL via `rate_limits` fixed windows:
  `property_write` 60/hour, `verification_submit` 10/hour, `account_delete`
  5/hour, `admin_action` 600/hour, `admin_broadcast` 30/hour.

## 9. Verification checklist

- [ ] `flutter analyze` and `flutter test` pass locally.
- [ ] `.env` has the real URL and public anon/publishable key (not service_role).
- [ ] Migration `0001_init.sql` ran without errors.
- [ ] `supabase/verify_setup.sql` shows all tables/RLS/RPCs/buckets/Realtime entries.
- [ ] `.\tool\verify_supabase.ps1` shows Auth health and properties REST as `[OK]`.
- [ ] Email provider enabled; "Confirm email" matches your desired flow.
- [ ] Redirect URLs include `http://localhost:8765/#/reset-password`,
      your production `/#/reset-password` URL and
      `mgarh://auth/reset-password`.
- [ ] Forgot-password email opens the "Set a new password" screen and updates
      the password.
- [ ] App starts with `--dart-define` credentials and no setup banner.
- [ ] Register a renter and an owner; confirm rows appear in `profiles` and
      `public_profiles`.
- [ ] Owner creates a draft, uploads images, submits for review.
- [ ] Admin approves the listing; owner receives the in-app notification.
- [ ] Owner submits verification documents; admin reviews and approves.
- [ ] Broadcast notification appears for active users.
- [ ] Account deletion removes the user's rows and signs the client out.
- [ ] Never commit service-role keys or `.env` files.

## Troubleshooting

| Symptom | Likely cause / fix |
| --- | --- |
| Banner says "Supabase is not configured" | App was launched/built without `--dart-define` flags or `.env` is empty. Run via `tool\run_app.ps1` / `tool\build_app.ps1` or pass both defines; check console for the sanitized `[MGARH] Supabase not configured: ...` reason. Built APK/web artifact must be rebuilt with defines too. |
| Banner says "Supabase could not start" | URL/key format passed validation but `Supabase.initialize` threw (network/project paused/bad URL). Check the sanitized console error, confirm the project is active in the Supabase dashboard. |
| `.env` values not picked up | `.env` must be in the repo root, `KEY=VALUE` format, no spaces around `=` issues; environment variables override `.env`. |
| Sign-up returns "verify your email" error | "Confirm email" is enabled; disable it in Auth > Providers > Email |
| Password-reset email link shows "redirect URL not allowed" or opens the home page | Add the exact `/#/reset-password` URL (and `mgarh://auth/reset-password` for Android) to Auth > URL Configuration > Redirect URLs, then request a new link |
| Password-reset link says "Code verifier could not be found" | Open the link in the same browser/app where it was requested, or request a fresh link there |
| Reset screen says the link is invalid or expired | The link was already used or expired; request a new reset link from Forgot password |
| RPC returns permission denied | User role is not owner/admin, account is not active, or migration grants were not applied |
| Storage upload denied | File type/size outside bucket policy or path does not follow the bucket layout above |
| Realtime notifications don't update | Confirm the table was added to the `supabase_realtime` publication and RLS allows the user to select it |
