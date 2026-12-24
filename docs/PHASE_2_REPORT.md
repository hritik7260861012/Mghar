# MGARH — Phase 2 Report

> Historical report from the pre-Supabase implementation. Firebase references
> below describe the state at that time; see
> [SUPABASE_SETUP.md](SUPABASE_SETUP.md) for the current backend.

**Status:** TESTING COMPLETE — OWNER ACTIONS PENDING

Phase 2 delivers the live marketplace workflows on top of the Phase 1
foundation. All privileged writes run through authenticated Cloud Functions
callables (`asia-south1`), the client remains untrusted, and Firestore/Storage
rules continue to deny by default.

## 1. Scope delivered

| Requirement | Status | Where |
| --- | --- | --- |
| Owner listing CRUD (add/edit/delete/submit) | Done | `lib/features/owner/owner_property_form_screen.dart`, `lib/features/dashboard/owner_dashboard_screens.dart`, `functions/src/properties.ts` |
| Listing photo upload | Done | `MediaStorageService.uploadPropertyImage`, `storage.rules` (cross-service owner check) |
| Admin listing moderation (approve/reject + reason) | Done | `lib/features/admin/admin_screens.dart`, `moderateProperty` |
| Owner verification submission | Done | `lib/features/owner/owner_verification_screen.dart`, `submitOwnerVerification` |
| Admin verification review + document view | Done | `AdminVerificationsScreen`, `reviewOwnerVerification`, `MediaStorageService.getDownloadUrl` |
| Push notification delivery (FCM) | Done | `functions/src/helpers.ts` (`sendPushToEntries`), `functions/src/notifications.ts`, raw token fix in `user_data_source.dart` |
| Admin broadcast notifications | Done | `AdminBroadcastScreen`, `broadcastNotification` |
| Account deletion | Done | `SettingsScreen` → `AuthRepository.deleteAccount`, `deleteMyAccount` |
| Backend rate limiting | Done | `functions/src/helpers.ts` (`enforceRateLimit`), `rate_limits/{action}_{uid}` |
| Rules unit tests against emulator | Done | `functions/test/rules.test.mjs` (17 tests) |
| Phase 3 work (bookings, chat, payments) | Not started | `booking_requests` rules remain deny-all |

## 2. Backend (Cloud Functions)

Region: `asia-south1` (matches `AppConfig.functionsRegion`).

### Callables

| Callable | Auth | Rate limit | Behaviour |
| --- | --- | --- | --- |
| `saveProperty` | Owner role + active | `property_write` 60/h | Creates a draft when `propertyId` is omitted (returns `propertyId`). Updates check stored ownership, reject edits while `pendingApproval`, reset moderation fields and move to `draft`/`pendingApproval`. Server-managed fields are never accepted from input. Image URLs must be under `properties/{propertyId}/images/`. |
| `deleteProperty` | Owner + active | `property_write` 60/h | Checks stored ownership, deletes Storage folder and document. |
| `moderateProperty` | Admin claim | `admin_action` 600/h | Approve/reject only `pendingApproval` listings. Approve sets `publishedAt` and syncs `ownerVerified` from `owner_verifications/{ownerId}`. Reject stores `rejectionReason`. Audit + owner notification. |
| `submitOwnerVerification` | Owner role + active | `verification_submit` 10/h | Validates 1–5 document paths under `verification_documents/{uid}/`, checks Storage file existence, blocks while pending/approved, deletes removed old documents, notifies owner. |
| `reviewOwnerVerification` | Admin claim | `admin_action` 600/h | Approve/reject pending records; reject requires notes. Updates `public_profiles.isOwnerVerified` and `properties.ownerVerified` for owned listings. Audit + notification. |
| `deleteMyAccount` | Signed-in + active | `account_delete` 5/h | Requires `auth_time` within 10 minutes (else `failed-precondition` with `{reason: 'requires-recent-login'}`). Deletes owned listings + Storage, user document subtree, public profile, verification record, rate-limit docs, Auth user; writes audit entry. |
| `broadcastNotification` | Admin claim | `admin_broadcast` 30/h | Writes in-app notifications for active users (max 5000 per run), sends FCM multicast in 500-token chunks, removes invalid tokens, writes audit entry, returns `{recipients, delivered, failed}`. |

Existing Phase 1 callables/triggers remain: `setAdminClaim`,
`bootstrapFirstAdmin`, `auditAdminSettingsWrite`.

### Shared helpers

- `validation.ts` — strict input parsing (`asRecord`, `requireString`,
  `requireInt`, `requireOneOf`, `requireId`, `requireStringList`, …).
- `helpers.ts` — `requireSignedIn/Admin/ActiveUser/Owner`, `enforceRateLimit`
  (Firestore transaction, fixed window, throws `resource-exhausted`),
  `writeAudit`, `deleteStoragePrefix/File`, `sendPushToEntries`, `notifyUser`,
  `deleteAuthUser`.

## 3. Security rules and indexes

- `firestore.rules`
  - `users/{uid}/devices`: allow-list `platform`, `token`, `createdAt`,
    `updatedAt`; platform enum `android|ios|web|other`; token length 20–4096;
    server timestamps on create.
  - `rate_limits/{limitId}`: read/write denied.
  - `properties`, `owner_verifications`, `admin_audit_logs`, `admin_settings`,
    `booking_requests`: writes remain backend-only / denied.
- `storage.rules`
  - `properties/{id}/images/{file}`: public read; create/update/delete require
    signed-in, active account and stored property ownership via cross-service
    `firestore.get`; image MIME types ≤ 5 MB.
  - `properties/{id}/videos/{file}`: public read, backend-only writes.
  - Verification documents: owner + admin read, owner write, ≤ 10 MB.
  - Admin claim lookup uses `request.auth.token.get('admin', false)` so tokens
    without the claim do not raise evaluation errors.
- `firestore.indexes.json`: added `owner_verifications` (`status` ASC,
  `submittedAt` DESC) and `properties` (`ownerId` ASC, `status` ASC,
  `createdAt` DESC).

## 4. Flutter client

### Data layer

- `cloud_functions: ^7.1.0`; `CallableDataSource` wraps
  `FirebaseFunctions.instanceFor(region: AppConfig.functionsRegion)` with
  emulator wiring in `firebase_bootstrap.dart` (`MGARH_FUNCTIONS_EMULATOR_PORT`,
  default 5001).
- `ErrorMapper` maps `FirebaseFunctionsException` (checked before
  `FirebaseException`): `unauthenticated` → `authSessionExpired`,
  `permission-denied` → `permissionDenied`, `invalid-argument`/`out-of-range` →
  `invalidInput`, `not-found`/`unimplemented` → `documentNotFound`,
  `already-exists`/`aborted` → `conflict`, `failed-precondition` →
  `preconditionFailed` (or `authRequiresRecentLogin` when details reason is
  `requires-recent-login`), `resource-exhausted` → `rateLimited`,
  `unavailable`/`deadline-exceeded` → `networkUnavailable`, `internal` →
  `serviceUnavailable`, `data-loss` → `invalidData`.
- `PropertyRepository.saveProperty/deleteProperty`; `PropertyDraft` +
  `PropertyDraftValidator` (title 5–120, description 20–4000, city/state 2–80,
  locality 2–100, optional 6-digit PIN not starting with 0, rent 100–10,000,000,
  deposit 0–100,000,000, optional lat/lng pair in range, max 8 images).
- `VerificationRepository` (`getForOwner`, `submit`, `review`) +
  `VerificationDataSource`.
- `AdminRepository.moderateProperty/broadcastNotification` with `BroadcastResult`.
- `AuthRepository.deleteAccount` + `AuthController.deleteAccount`.
- `MediaStorageService.uploadPropertyImage/getDownloadUrl`.
- Device token fix: `saveDeviceToken` now persists the raw `token` field;
  `devicePlatformName()` normalizes to `android`/`ios`/`web`/`other`.
- `Unavailable*` implementations added/updated for all new methods so
  placeholder/test environments compile and fail closed.

### UI

- **Owner**
  - `OwnerPropertyFormScreen` (new/edit): full listing form, multi-photo picker
    (max 8, compressed), draft save, submit-for-review confirmation, read-only
    notice while under review.
  - `OwnerPropertiesScreen`: status badge, rejection reason, edit / submit /
    delete actions with confirmations.
  - `OwnerDashboardScreen`: real verification status tile.
  - `OwnerVerificationScreen`: status card, reviewer notes, document upload /
    remove / resubmit.
- **Admin**
  - `AdminDashboardScreen`: live moderation notice.
  - `AdminPropertiesScreen`: approve / reject (reason dialog) on pending
    listings.
  - `AdminVerificationsScreen`: pending verification cards with document list,
    external document viewer, approve / reject (notes dialog).
  - `AdminBroadcastScreen`: title + body composer with confirmation and
    recipient/delivery result snackbar.
  - `AdminPlaceholderScreen` remains only for admin settings.
- **Settings**
  - Delete account section with destructive confirmation and localized errors
    (including recent-login requirement).
- **Routing**
  - `/owner/properties/add` → `OwnerPropertyFormScreen`.
  - `/owner/properties/:propertyId/edit` → `OwnerPropertyFormScreen`.
  - `/owner/verification` → `OwnerVerificationScreen`.
  - `/admin/notifications` → `AdminBroadcastScreen`.
  - `OwnerFeaturePlaceholderScreen` removed.

### Localization

All new strings were added to `app_localizations.dart`,
`app_localizations_en.dart` and `app_localizations_hi.dart` (compile-time
enforced). New `AppErrorCode.rateLimited` and `preconditionFailed` messages are
localized in both languages.

## 5. Verification performed

| Check | Result |
| --- | --- |
| `cd functions && npm run build` | Pass |
| `flutter analyze` | Pass (0 issues) |
| `flutter test` | Pass (52 tests: 33 existing + 8 validator + 11 error-mapper) |
| `cd functions && npm run test:rules` | Pass (17 rules tests on Firestore + Storage emulators) |

Rules tests cover: device token allow-list/validation (missing token, bad
platform, short token, suspended/other user), property public/owner/admin
reads and denied writes, verification read privacy, `rate_limits` deny-all,
audit log read-only for admins, `booking_requests` deny-all, listing image
ownership + MIME checks, backend-only videos, and private verification
document access.

## 6. Not verified locally (owner actions)

The repository still ships placeholder Firebase options
(`lib/firebase_options.dart`), so real-project checks cannot run here:

- [ ] Replace placeholder options with `flutterfire configure`.
- [ ] Deploy rules, indexes, Storage rules and Functions:
      `firebase deploy --only firestore:rules,firestore:indexes,storage,functions`.
- [ ] Configure FCM (web VAPID key + `firebase-messaging-sw.js`, Android
      `google-services.json`).
- [ ] End-to-end owner listing flow: draft → photo upload → submit → admin
      approve/reject → owner notification.
- [ ] End-to-end verification flow: upload documents → admin view/review →
      verified badge on listings.
- [ ] Push delivery on real Android and web devices, including invalid-token
      cleanup.
- [ ] Account deletion end to end, including recent-login prompt.
- [ ] OTP on a Blaze project, App Check enforcement, and store signing.

## 7. Deliberate boundaries

- Phase 3 features (bookings, chat, payments) are not started.
  `booking_requests` remains deny-all in rules; dashboards still show
  clearly labelled "coming soon" placeholders.
- No fake listings, demo users or mocked data were added.
- No Google Maps SDK was added; coordinates remain optional and external map
  links still open via `url_launcher`.
- Admin access still requires the trusted `admin` custom claim only.
