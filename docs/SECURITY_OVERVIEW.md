# MGARH — Security Overview

This document describes the current security model on **Supabase free tier**:
what is trusted, what is enforced where, and which controls remain owner
actions. The source of truth is `supabase/migrations/0001_init.sql`.

## 1. Trust boundaries

```
┌─────────────────────────────┐        ┌──────────────────────────────┐
│ Flutter client (untrusted)  │        │ Supabase (trusted)           │
│  • UI + route guards        │  HTTPS │  • Auth + JWTs               │
│  • local preferences        │───────▶│  • Postgres RLS policies     │
│  • never holds secrets      │        │  • Storage object policies   │
└─────────────────────────────┘        │  • SECURITY DEFINER RPCs     │
                                       └──────────────────────────────┘
```

- The client is **untrusted**. Route guards, hidden buttons and role checks in
  Dart are UX only.
- RLS policies, Storage policies, column triggers and RPC checks are the actual
  authorization boundary.
- Privileged workflows run in SQL `SECURITY DEFINER` functions that bypass RLS
  deliberately, validate input, enforce rate limits and write audit logs.
- The `service_role` key bypasses RLS and must never be shipped in the app; it
  stays in the Supabase dashboard/backend only.

## 2. Authentication

| Method | Status | Notes |
| --- | --- | --- |
| Email + password | Implemented | Registration, sign-in, password reset, email verification entry point |
| Phone OTP | Unavailable on free tier | Supabase free tier has no SMS provider; methods return `authPhoneVerificationFailed` |
| Anonymous | Not used | No anonymous sessions are created |
| Social providers | Not implemented | Seam exists; not implemented |
| Admin registration | **Blocked** | `create_my_profile` only permits `renter`/`owner` |

`AuthController` loads the private `profiles` row after an auth state change.
If the profile is missing, the session is treated as unauthorized. If
`account_status` is not `active`, the app signs the user out and shows a
localized error.

**Email confirmation:** by default Supabase enables "Confirm email", which
returns no session on sign-up. The app throws a clear
`authEmailNotVerified` error in that case. For seamless free registration,
disable "Confirm email" in Authentication > Providers > Email (documented in
`docs/SUPABASE_SETUP.md`).

## 3. Roles and administrator access

| Role | Source | Capabilities |
| --- | --- | --- |
| Renter | `profiles.role` | Discover, favorite, profile, future bookings |
| Owner | `profiles.role` | Owner dashboard, own listings (via RPCs), verification submission |
| Admin | Protected `profiles.role = 'admin'` | Admin dashboards, moderation, verification review, broadcasts |

Rules that matter:

- `create_my_profile` creates both `profiles` and `public_profiles` atomically
  and only accepts `renter` or `owner`; email is derived from `auth.users`.
- `profiles` updates are guarded by the `profiles_protect_fields` trigger:
  clients cannot change `id`, `email`, `role`, `account_status`,
  `email_verified`, `phone_verified` or `created_at`.
- `public_profiles` updates are guarded by `public_profiles_protect_fields`:
  clients cannot change `id`, `role`, `is_owner_verified` or `created_at`.
- `is_admin()` reads the protected `profiles.role` of `auth.uid()`;
  `AuthSession` verifies it and an account whose admin lookup fails is
  downgraded to renter.
- Admin bootstrap happens only from the dashboard/SQL editor:
  `update public.profiles set role = 'admin' where email = '...';`
  The account must sign out and back in.
- `notifications` updates are guarded by `notifications_protect_fields`: only
  read state can be changed by clients.

Even if an attacker edits a client payload, the writes are rejected by triggers
and RLS, and admin-only RPCs check `is_admin()` on the server.

## 4. Row Level Security — control summary

All tables have RLS enabled and default-deny (no policy = no access).

| Table | Read | Write |
| --- | --- | --- |
| `profiles` | self or admin | self update only (immutable fields trigger-guarded); insert via `create_my_profile`; delete denied |
| `public_profiles` | public (anon + authenticated) | self update (guarded); admin delete; insert via RPC only |
| `properties` | approved listings public; owner reads own; admin reads all | **denied** — RPCs (`save_property`, `delete_property`, `moderate_property`) |
| `favorites` | own only | own insert/update/delete, active accounts only |
| `owner_verifications` | owner or admin | **denied** — RPCs (`submit_owner_verification`, `review_owner_verification`) |
| `property_reports` | reporter or admin | active user inserts own `open` report with 3–120 char reason; admin update/delete |
| `support_requests` | own or admin | active user inserts own `open` request (subject 4–120, message 10–2000); admin update/delete |
| `notifications` | own or admin | own update only (`is_read`/`read_at` via trigger); insert/delete denied — RPCs only |
| `devices` | own only | active user insert/update own device (`platform` enum, token 20–4096); owner delete |
| `admin_audit_logs` | admin | **denied** — server/RPC writes only |
| `admin_settings` | admin | **denied** — server writes only |
| `rate_limits` | **denied** | **denied** |
| `booking_requests` | **denied** | **denied** (Phase 3) |

Additional properties:

- Table grants are explicit: `anon` only gets `select` on `public_profiles` and
  `properties`; `authenticated` gets the operations matching the policies;
  `service_role` keeps full access.
- Internal helper functions (`enforce_rate_limit`, `write_audit`,
  `notify_user`, `require_*`, validation helpers) have `EXECUTE` revoked from
  `public`, `anon` and `authenticated`.
- Public RPCs are executable by `authenticated` only.
- Audit logs and settings are readable by admins but never writable by clients.

## 5. RPC workflows and rate limiting

All privileged writes are SQL `SECURITY DEFINER` functions replacing the old
Cloud Functions. Each RPC:

- verifies authentication, and for privileged actions `is_admin()` or owner
  role before reading or writing anything;
- re-reads `profiles.account_status` and requires `active` where relevant;
- enforces a fixed-window rate limit stored in `rate_limits` (key
  `{action}_{uid}`, `FOR UPDATE` locked);
- validates input shape, lengths, enums, ownership and server-managed fields
  server-side;
- writes `admin_audit_logs` for moderation, verification, broadcast and
  account actions;
- notifies affected owners via the `notifications` table.

Limits: `property_write` 60/hour, `verification_submit` 10/hour,
`account_delete` 5/hour, `admin_action` 600/hour, `admin_broadcast` 30/hour.
Exceeding a limit raises SQLSTATE `MG429`, mapped to `rateLimited`.

| RPC | Access | Purpose |
| --- | --- | --- |
| `create_my_profile` | signed-in | Create `profiles` + `public_profiles` atomically (renter/owner only) |
| `save_property` | active owner | Create/update own listing; resets moderation fields |
| `delete_property` | active owner | Delete own listing + `property-images` objects |
| `moderate_property` | admin | Approve/reject pending listings; audit + notify owner |
| `submit_owner_verification` | active owner | Submit/resubmit 1–5 existing private docs; rate limited |
| `review_owner_verification` | admin | Approve/reject pending verification; syncs verified flags; audit + notify |
| `delete_my_account` | signed-in, recent login | Delete profile data, listings, files and related rows; audit. `auth.users` row requires dashboard/service role |
| `broadcast_notification` | admin | In-app notification to up to 5000 active users; audit |

`delete_my_account` requires a recent sign-in: `auth_time`, `amr[0].timestamp`
or access-token `iat` within 10 minutes, otherwise it raises SQLSTATE `MG410`
(`requires-recent-login`). Remote push is not sent on the free tier;
`broadcast_notification` reports `delivered = recipients` and `failed = 0`.

### Error mapping

Repositories translate Supabase errors via `ErrorMapper`:

| Signal | App code |
| --- | --- |
| `MG429`, Auth rate limits, Storage `429` | `rateLimited` |
| `MG412` | `preconditionFailed` |
| `MG410`, Auth `reauthentication_needed` | `authRequiresRecentLogin` |
| `MG409`, Postgres `23505`/`23503` | `conflict` |
| `MG404`, `PGRST116`, `P0002`, Storage `404` | `documentNotFound` |
| `MG403`, `42501`, Storage `401`/`403` | `permissionDenied` |
| `MG400`, `23514`, `22P02`, `P0001` | `invalidInput` |
| `MG401`, `PGRST301/302/303` | `authSessionExpired` |
| `57014` | `serviceUnavailable` |
| Storage `413` | `storageTooLarge` |

## 6. Storage policies

Source: `supabase/migrations/0001_init.sql` (buckets + policies on
`storage.objects`).

| Bucket | Public | Policy |
| --- | --- | --- |
| `profile-images` | yes | Public read; authenticated user writes/deletes under `{uid}/...`; `jpeg`/`png`/`webp`; ≤ 5 MB |
| `property-images` | yes | Public read; active owner of `{propertyId}` writes/deletes under `{propertyId}/images/...`; `jpeg`/`png`/`webp`; ≤ 5 MB |
| `verification-documents` | **no** | Owner or admin read; owner writes/deletes under `{uid}/...`; `pdf`/`jpeg`/`png`/`webp`; ≤ 10 MB |

- `save_property` re-validates every image URL (https, ≤ 700 chars, matching
  `/storage/v1/object/public/property-images/{propertyId}/images/` and its
  percent-encoded form), requires ≤ 8 unique images, and creates listings with
  zero images.
- `submit_owner_verification` re-validates 1–5 unique `{uid}/{file}` paths
  (`file` 1–120 chars, `[A-Za-z0-9._-]+`), confirms the objects exist in
  `verification-documents`, and cleans up removed previous docs.
- Client-side `MediaValidator` provides fast localized feedback but is not the
  security boundary; bucket limits and policies enforce independently.
- Admins view private documents through short-lived signed URLs.

## 7. App Check, messaging and free-tier notes

- `AppCheckService` is a no-op stub (`activated: false`) because App Check does
  not apply to Supabase; protection comes from RLS, Storage policies and RPCs.
- `SupabaseMessagingService` is a no-op kept behind the existing interface:
  permission requests return true, token retrieval returns null and token
  streams are empty. In-app notifications arrive via Supabase Realtime.
- **Account deletion limitation:** deleting the `auth.users` row requires the
  service role key, which must never ship in the app. `delete_my_account`
  removes all MGARH rows and stored object rows, writes the audit log, and the
  client signs out. Remove the login from Authentication > Users in the
  dashboard if you also want to free the email for re-registration.
- **Storage cleanup in SQL:** RPCs delete rows from `storage.objects` directly
  as a best-effort free-tier cleanup; the Storage API may retain orphaned
  bytes until its own cleanup runs.

## 8. Secrets and configuration

- Flutter configuration uses `String.fromEnvironment` via `--dart-define`. No
  `.env` file is bundled into the client.
- `.env.example` lists variable names with placeholder values only.
- `MGARH_SUPABASE_URL` and `MGARH_SUPABASE_ANON_KEY` are public client
  identifiers (anon/publishable key), not secrets; the **service_role** key,
  database password and SMTP credentials must stay in the Supabase dashboard or
  a backend secret store.
- `.gitignore` excludes build outputs, `.env`, generated platform files and
  local tool caches.

## 9. Privacy and data minimization

- Public profiles never include email or phone.
- Private account rows are self/admin readable only.
- Verification documents are private and referenced by path, not copied into
  public rows.
- Notification bodies must not include phone numbers, addresses or private
  booking notes; deep-link payloads carry ids/routes, not personal data.
- No Aadhaar/PAN/bank/payment data is collected in Phase 2.
- `public_profiles` and approved `properties` are the only intentionally public
  data.

## 10. Transport and platform hardening

- All Supabase traffic uses TLS/HTTPS.
- No Maps SDK is embedded; location actions open external HTTPS URLs.
- Android manifest requests only `INTERNET` and `POST_NOTIFICATIONS`.
- Web builds are static; host with SPA rewrites to `index.html`.
- Bootstrap fails closed: empty/placeholder credentials show the localized
  setup banner and wire `Unavailable*` repositories.

## 11. Known limitations / owner actions

| Risk | Mitigation / action |
| --- | --- |
| Migration not applied | Run `supabase/migrations/0001_init.sql` in the SQL editor or `supabase db push` |
| Email confirmation returns no session | Disable "Confirm email" for seamless sign-up, or verify email before access |
| Phone OTP unavailable | Free tier has no SMS provider; email/password is the supported flow |
| Rate limits are fixed-window per uid | Enforced in SQL; also configure Auth rate limits/quotas in the dashboard |
| Free-text search is client-side | Move to a dedicated search service as catalogue grows |
| No E2E tests against a real project | Owner must run the checklist in `SUPABASE_SETUP.md` |
| Account auth row removal is manual | Delete from Authentication > Users in the dashboard when freeing an email |
| Admin bootstrap is manual SQL | Set `profiles.role = 'admin'` for the first admin; admin writes are audited |

## 12. Security review checklist

- [ ] `supabase/migrations/0001_init.sql` applied to the production project.
- [ ] Email provider configured and "Confirm email" setting matched to desired flow.
- [ ] First admin promoted via SQL, then signed out/in; no client-side admin creation path.
- [ ] Public RPC `EXECUTE` grants verified; internal helper functions revoked.
- [ ] Storage buckets exist with the documented public/private, size and MIME settings.
- [ ] Realtime publication contains the required tables.
- [ ] No `service_role` key or `.env` file committed to git.
- [ ] Leaked-password protection / Auth rate limits reviewed in the Supabase dashboard.
- [ ] RLS policies spot-checked with a non-admin test account.
