# MGARH — Security Overview

This document describes the Phase 2 security model: what is trusted, what is
enforced where, and which controls remain owner actions. It is deliberately
specific so the rules can be reviewed against the code.

## 1. Trust boundaries

```
┌─────────────────────────────┐        ┌──────────────────────────────┐
│ Flutter client (untrusted)  │        │ Firebase (trusted)           │
│  • UI + route guards        │  HTTPS │  • Auth + ID tokens          │
│  • local preferences        │───────▶│  • Firestore rules           │
│  • never holds secrets      │        │  • Storage rules             │
└─────────────────────────────┘        │  • Cloud Functions (Admin)   │
                                       └──────────────────────────────┘
```

- The client is **untrusted**. Route guards, hidden buttons and role checks in
  Dart are UX only.
- Firestore/Storage rules are the actual authorization boundary.
- Admin SDK code (Cloud Functions) bypasses rules and is therefore the only
  place allowed to write sensitive state.

## 2. Authentication

| Method | Status | Notes |
| --- | --- | --- |
| Email + password | Implemented | Registration, sign-in, reset, verification entry point |
| Phone OTP | Implemented | Sign-in and link-to-existing-account flows |
| Anonymous | Not used | No anonymous sessions are created |
| Social providers | Not in Phase 1 | Seam exists; not implemented |
| Admin registration | **Blocked** | Public roles are renter/owner only |

`AuthController` loads the private `users/{uid}` profile after an auth state
change. If the profile is missing, the session is treated as unauthorized. If
`accountStatus` is not `active`, the app signs the user out and shows a
localized error.

## 3. Roles and administrator claims

| Role | Source | Capabilities |
| --- | --- | --- |
| Renter | `users/{uid}.role` | Discover, favorite, profile, future bookings |
| Owner | `users/{uid}.role` | Owner dashboard, own listings (create/edit/delete via callables), verification submission |
| Admin | **Trusted custom claim `admin` + role** | Admin dashboards, moderation |

Rules that matter:

- A client can only create a `users/{uid}` document with `role` in
  `['renter', 'owner']`.
- A client can never update `role`, `email`, `accountStatus`, `emailVerified`
  or `phoneVerified`.
- `isAdmin()` checks the **ID token claim**, not the Firestore profile:
  `request.auth.token.admin == true`.
- Admin claim assignment happens only in `setAdminClaim` /
  `bootstrapFirstAdmin` (Cloud Functions). `setAdminClaim` requires the caller
  to already be an admin, and self-revocation is blocked to prevent lockout.
- Every claim change writes an `admin_audit_logs` entry.

Even if an attacker edits `users/{uid}.role` in a compromised client, rules
reject the write, and the claim check still fails.

## 4. Firestore rules — control summary

Source of truth: `firestore.rules` (deny by default).

| Collection | Read | Write |
| --- | --- | --- |
| `users/{uid}` | self or admin | self, restricted fields, create renter/owner only |
| `users/{uid}/favorites` | self | self, exact field allow-list |
| `users/{uid}/notifications` | self or admin | self may only set `isRead`/`readAt`; create/delete denied |
| `users/{uid}/devices` | self | self, active accounts, allow-list incl. raw `token` |
| `public_profiles` | public | self, restricted fields, no admin role |
| `properties` | approved / owner / admin | **denied** — trusted callables (`saveProperty`, `deleteProperty`, `moderateProperty`) |
| `owner_verifications` | owner or admin | **denied** — trusted callables (`submitOwnerVerification`, `reviewOwnerVerification`) |
| `property_reports` | reporter or admin | create by active user; update/delete admin |
| `support_requests` | admin | create by active user; update/delete admin |
| `admin_audit_logs` | admin | **denied** |
| `admin_settings` | admin | **denied** |
| `rate_limits` | **denied** | **denied** |
| `booking_requests` | **denied** | **denied** (Phase 3) |

Additional properties of the rules:

- `isActiveUser()` re-reads `users/{uid}.accountStatus` on every user write, so
  a suspended account cannot keep writing with an old token.
- Create paths validate field allow-lists, string lengths, roles, statuses and
  server timestamps.
- Updates use `diff().affectedKeys().hasOnly([...])` to prevent field smuggling.
- Audit logs and settings are readable by admins but never writable by clients.

## 5. Cloud Storage rules

Source: `storage.rules`.

- Default deny for unknown paths.
- Profile images: public read, owner-only write, image MIME types only,
  ≤ 5 MB.
- Listing images: public read; create/update/delete require an active signed-in
  account that owns the property, checked with cross-service rules
  (`firestore.get(/databases/(default)/documents/properties/$(propertyId))`),
  image MIME types only, ≤ 5 MB. The `saveProperty` callable re-validates every
  image URL against the `properties/{propertyId}/images/` prefix.
- Listing videos: public read, **backend only**.
- Verification documents: owner + admin read, owner write, `pdf`/image MIME
  types, ≤ 10 MB.
- Client-side `MediaValidator` provides fast localized feedback but is not the
  security boundary; rules enforce size and type independently.

## 6. App Check

`AppCheckService` activates:

- Android debug builds: `AndroidDebugProvider`.
- Android release builds: `AndroidPlayIntegrityProvider`.
- Web: `ReCaptchaV3Provider` using `MGARH_APPCHECK_WEB_SITE_KEY`.
- If web App Check is not configured, activation is skipped and the result is
  recorded in the bootstrap diagnostics.

Enforcement is **not** enabled in code. It must be enabled in the Firebase
Console only after verified production traffic is observed. This avoids
locking out legitimate clients during rollout.

## 7. Secrets and configuration

- Flutter configuration uses `String.fromEnvironment` / `bool.fromEnvironment`
  via `--dart-define`. No `.env` file is bundled into the client.
- `.env.example` lists variable names with placeholder values only.
- `lib/firebase_options.dart` is committed as placeholders until
  `flutterfire configure` replaces it. Firebase client identifiers are not
  secrets, but real values should still be reviewed before publishing.
- Backend secrets (`MGARH_BOOTSTRAP_ADMIN_EMAIL`, future service credentials)
  belong in `functions/.env` (gitignored) or Secret Manager.
- `.gitignore` excludes build outputs, `.env`, `node_modules`, generated
  Firebase platform files where applicable.

## 8. Privacy and data minimization

- Public profiles never include email or phone.
- Private account documents are self/admin readable only.
- Verification documents are private and referenced by path, not copied into
  public collections.
- FCM payloads are restricted to the fields in `PushMessage`; the design
  forbids private booking notes, identity data and contact details in
  notifications.
- No Aadhaar/PAN/bank/payment data is collected in Phase 2.
- `public_profiles` is the only intentionally public user collection.
- Verification documents are visible only to the owning owner and trusted
  admins (Firestore rules + Storage rules + admin claim).

## 9. Transport and platform hardening

- All Firebase traffic uses TLS.
- No Maps SDK is embedded; location actions open external HTTPS URLs.
- Android manifest requests only `INTERNET` and `POST_NOTIFICATIONS`.
- Web builds are static; hosting rewrites all routes to `index.html`.
- Debug-only App Check provider is gated by `kDebugMode`.

## 9b. Backend callables and rate limiting

Phase 2 moves all privileged writes into `asia-south1` callable functions
(`functions/src`). Each callable:

- verifies authentication, and for privileged actions the admin custom claim
  or owner role, before reading or writing anything;
- re-reads the caller's `users/{uid}.accountStatus` and requires `active`;
- enforces a fixed-window rate limit stored in `rate_limits/{action}_{uid}`
  inside a Firestore transaction (clients can neither read nor reset these
  documents);
- validates input shape, lengths, enums and ownership server-side; server-managed
  fields (`status`, `isFeatured`, `ownerVerified`, `publishedAt`, moderation
  metadata) are never accepted from the caller;
- writes `admin_audit_logs` for moderation, verification and account actions.

Limits: `property_write` 60/hour, `verification_submit` 10/hour,
`account_delete` 5/hour, `admin_action` 600/hour, `admin_broadcast` 30/hour.
`deleteMyAccount` additionally requires a fresh sign-in (`auth_time` within
10 minutes) and otherwise returns `failed-precondition` with
`{reason: 'requires-recent-login'}`. `broadcastNotification` caps one run at
5000 active users and cleans up invalid FCM tokens reported by the messaging
service.

## 10. Error handling and information leakage

- Repositories translate platform errors into stable `AppErrorCode`s.
- UI messages are localized and do not expose stack traces or raw SDK errors.
- Debug messages are separate from user-facing messages.
- Auth errors deliberately do not reveal whether an email exists, except where
  Firebase itself does.

## 11. Known limitations / owner actions

| Risk | Mitigation / action |
| --- | --- |
| Rules are undeployed | Deploy with `firebase deploy --only firestore:rules,storage` |
| Functions not deployed | Deploy `functions/`, set bootstrap email, then remove it |
| App Check not enforced | Observe metrics, then enable enforcement in console |
| Rate limits are fixed-window per uid | Enforced in `rate_limits` by callables; also enable App Check and Auth quotas |
| Free-text search is client-side | Move to a dedicated search service as catalogue grows |
| No E2E tests against a real project | Owner must run the checklist in `FIREBASE_SETUP.md` |
| Account deletion implemented but undeployed | Deploy functions; `deleteMyAccount` requires recent login and audits every deletion |
| Admin claim bootstrap is one-time | Marker doc prevents replay; rotate via another admin |

## 12. Security review checklist

- [ ] `firestore.rules` and `storage.rules` deployed to the production project.
- [x] Rules unit tests run against the emulator (`cd functions && npm run test:rules`, 17 tests).
- [ ] All admin accounts use the custom claim; no profile-only admins.
- [ ] Bootstrap environment variable removed after first use.
- [ ] App Check metrics clean before enforcement.
- [ ] SHA-1/SHA-256 fingerprints registered for release keystores.
- [ ] Authorized domains restricted to production hosts.
- [ ] Email enumeration protection enabled.
- [ ] No secrets in git history (`git log -p | Select-String` or a scanner).
- [ ] Firebase billing alerts configured.
