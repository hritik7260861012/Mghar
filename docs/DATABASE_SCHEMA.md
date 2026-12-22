# MGARH — Database Schema

Phase 2 uses Cloud Firestore (NoSQL) and Cloud Storage. The schema below is
the contract shared by the Flutter models, the security rules, the indexes and
the trusted Cloud Functions. All timestamps are Firestore server timestamps
written by the client or a trusted backend.

## 1. Collection map

```
users/{uid}                                private account
  ├── favorites/{propertyId}               saved listings
  ├── notifications/{notificationId}       private inbox
  └── devices/{tokenId}                    FCM device tokens

public_profiles/{uid}                      public display data
properties/{propertyId}                    listings
owner_verifications/{uid}                  private KYC record
property_reports/{reportId}                listing reports
support_requests/{requestId}               support tickets
admin_audit_logs/{logId}                   immutable audit trail
admin_settings/{settingId}                 trusted configuration
rate_limits/{action}_{uid}                 backend fixed-window counters
booking_requests/{requestId}               reserved (Phase 3)
```

## 2. `users/{uid}` — private account

Document id equals the Firebase Auth uid.

| Field | Type | Notes |
| --- | --- | --- |
| `uid` | string | Must equal the document id (rules enforce) |
| `fullName` | string | 2–80 characters |
| `email` | string | Normalized lowercase, ≤ 254 characters |
| `phone` | string \| absent | E.164 format, e.g. `+919876543210` |
| `role` | string | `renter` \| `owner` \| `admin`; clients can only create renter/owner |
| `preferredLanguage` | string | `en` \| `hi` |
| `profileImageUrl` | string \| null | Firebase Storage download URL |
| `accountStatus` | string | `active` \| `pendingVerification` \| `suspended` \| `deactivated` |
| `emailVerified` | bool | Mirrors Firebase Auth; client-created docs must be `false` |
| `phoneVerified` | bool | Set by trusted verification flows |
| `createdAt` | timestamp | Server timestamp |
| `updatedAt` | timestamp | Server timestamp |

**Rules:** owner or admin read. Owner may update only `fullName`,
`preferredLanguage`, `profileImageUrl`, `phone`, `updatedAt`. Role, email,
account status and verification flags are immutable from the client. Client
delete is denied; full account deletion runs through the trusted
`deleteMyAccount` callable (requires a recent sign-in, removes the Auth user,
profile, owned listings, Storage files and related records, and writes an audit
entry).

### `users/{uid}/favorites/{propertyId}`

| Field | Type | Notes |
| --- | --- | --- |
| `propertyId` | string | Equals document id |
| `propertyTitle` | string \| null | Snapshot for offline display |
| `city` | string \| null | Snapshot |
| `coverImageUrl` | string \| null | Snapshot |
| `monthlyRent` | number \| null | Snapshot |
| `createdAt` | timestamp | Server timestamp |

**Rules:** owner-only read/write; document id must match `propertyId`; active
accounts only.

### `users/{uid}/notifications/{notificationId}`

| Field | Type | Notes |
| --- | --- | --- |
| `title` | string | Localized already? No — store plain text or a key |
| `body` | string | Must not contain private contact data |
| `type` | string | `system` \| `account` \| `property` \| `booking` \| `verification` \| `support` |
| `isRead` | bool | Client may set true |
| `createdAt` | timestamp | Server timestamp |
| `data` | map | Small deep-link payload |

**Rules:** owner/admin read; owner may only flip `isRead` to true and set
`readAt`. Create/delete are backend-only.

### `users/{uid}/devices/{tokenId}`

The document id is a sanitized/truncated FCM token (`deviceDocumentId`); the
raw token is stored in the `token` field so trusted Cloud Functions can deliver
push notifications.

| Field | Type | Notes |
| --- | --- | --- |
| `platform` | string | `android` \| `ios` \| `web` \| `other` |
| `token` | string | Raw FCM registration token, 20–4096 characters |
| `createdAt` | timestamp | Server timestamp |
| `updatedAt` | timestamp | Server timestamp |

**Rules:** owner-only read/delete; active accounts only on create/update; exact
field allow-list (`platform`, `token`, `createdAt`, `updatedAt`) validated on
every write. Broadcast delivery reads the token via the Admin SDK only.

## 3. `public_profiles/{uid}` — public identity

| Field | Type | Notes |
| --- | --- | --- |
| `uid` | string | Equals document id |
| `displayName` | string | Public name |
| `role` | string | `renter` \| `owner` (never admin) |
| `city` | string \| null | Optional |
| `profileImageUrl` | string \| null | Public URL |
| `isOwnerVerified` | bool | Server-managed |
| `createdAt` | timestamp | Server timestamp |
| `updatedAt` | timestamp | Server timestamp |

**Rules:** anyone may read. The owner may create with `role` renter/owner and
`isOwnerVerified == false`; updates are limited to `displayName`, `city`,
`profileImageUrl`, `updatedAt`. Email and phone must never be copied here.

## 4. `properties/{propertyId}` — listings

| Field | Type | Notes |
| --- | --- | --- |
| `ownerId` | string | Auth uid of the owner |
| `title` | string | Listing title |
| `description` | string | Full description |
| `category` | string | `room` \| `pg` \| `flat` \| `hostel` |
| `city` | string | Search filter |
| `state` | string | Indian state |
| `locality` | string | Area/locality |
| `addressLine` | string \| null | Optional |
| `landmark` | string \| null | Optional |
| `pinCode` | string \| null | 6-digit Indian PIN |
| `latitude` | number \| null | Optional; external map links only |
| `longitude` | number \| null | Optional |
| `monthlyRent` | number | INR per month |
| `deposit` | number | INR |
| `furnishing` | string | `unfurnished` \| `semiFurnished` \| `furnished` |
| `imageUrls` | array<string> | Storage download URLs |
| `status` | string | `draft` \| `pendingApproval` \| `approved` \| `rejected` \| `archived` \| `rented` |
| `isFeatured` | bool | Admin/backend controlled |
| `ownerVerified` | bool | Admin/backend controlled |
| `availableFrom` | timestamp \| null | Optional |
| `createdAt` | timestamp | Server timestamp |
| `updatedAt` | timestamp | Server timestamp |
| `publishedAt` | timestamp \| null | Set on approval |
| `moderatedBy` | string \| null | Admin uid of last moderation |
| `moderatedAt` | timestamp \| null | Last moderation time |
| `rejectionReason` | string \| null | Shown to the owner when rejected |

**Rules (Phase 2):** read allowed when `status == approved` (public), or when
the caller is the owner, or the caller has the admin claim. All client writes
are denied; writes go through trusted callables:

- `saveProperty` — owner-only. Create returns `propertyId` for a draft; update
  checks stored ownership and rejects edits while `pendingApproval`. Any other
  owner edit resets moderation fields and moves the listing to `draft` or
  `pendingApproval`. Server-managed fields (`status`, `isFeatured`,
  `ownerVerified`, `publishedAt`, moderation metadata) can never be set by the
  caller. Image URLs must live under `properties/{propertyId}/images/`.
- `deleteProperty` — owner-only; deletes the document and its Storage folder.
- `moderateProperty` — admin-only; approve sets `publishedAt`, syncs
  `ownerVerified` from `owner_verifications/{ownerId}`; reject stores
  `rejectionReason`. Both write `admin_audit_logs` and notify the owner.

### Search queries and indexes

Public search uses equality filters on `status` (+ optional `city`,
`category`) and orders by `createdAt` or `monthlyRent`. Composite indexes are
defined in `firestore.indexes.json`:

- `status + createdAt`
- `status + city + createdAt`
- `status + category + createdAt`
- `status + city + category + createdAt`
- `status + monthlyRent`
- `status + city + monthlyRent`
- `status + category + monthlyRent`
- `status + city + category + monthlyRent`
- `status + isFeatured + createdAt`
- `ownerId + createdAt`
- `ownerId + status + createdAt`
- `owner_verifications: status + submittedAt`
- `property_reports: status + createdAt`
- `users: role + createdAt`

Free-text search is currently applied client-side over the fetched page
(title/locality), which keeps Phase 1 index requirements small. Phase 2 should
introduce a dedicated search index (for example Algolia or Firestore vector /
prefix fields) if catalogue size grows.

## 5. `owner_verifications/{uid}` — private KYC

Document id equals the owner uid.

| Field | Type | Notes |
| --- | --- | --- |
| `status` | string | `notSubmitted` \| `pending` \| `approved` \| `rejected` |
| `documentPaths` | array<string> | Private Storage paths |
| `reviewerUid` | string \| null | Admin uid |
| `reviewNotes` | string \| null | Internal notes; never public |
| `submittedAt` | timestamp \| null | |
| `reviewedAt` | timestamp \| null | |

**Rules:** owner/admin read only; all client writes denied. Submission runs
through `submitOwnerVerification` (owner-only, 1–5 documents under the caller's
own `verification_documents/{uid}/` prefix, files must exist in Storage,
previous removed files are cleaned up, rate limited). Review runs through
`reviewOwnerVerification` (admin-only; approve/reject with required reject
notes; updates `public_profiles.isOwnerVerified` and `properties.ownerVerified`
for all owned listings; writes an audit entry and notifies the owner). Documents
live under `verification_documents/{uid}/...` and are never public.

## 6. `property_reports/{reportId}` — abuse reports

| Field | Type | Notes |
| --- | --- | --- |
| `propertyId` | string | Reported listing |
| `reporterUid` | string | Must equal caller |
| `reason` | string | 3–120 characters |
| `details` | string \| null | Optional longer text |
| `status` | string | `open` \| `inReview` \| `resolved` \| `dismissed` |
| `createdAt` | timestamp | Server timestamp |

**Rules:** reporter/admin read; signed-in active users may create with
`reporterUid == request.auth.uid` and `status == open`; update/delete are
admin-only.

## 7. `support_requests/{requestId}` — support tickets

| Field | Type | Notes |
| --- | --- | --- |
| `uid` | string | Must equal caller |
| `subject` | string | 4–120 characters |
| `message` | string | 10–2000 characters |
| `status` | string | `open` \| `inProgress` \| `resolved` \| `closed` |
| `createdAt` | timestamp | Server timestamp |
| `updatedAt` | timestamp | Server timestamp |

**Rules:** admins read/update; signed-in active users may create for
themselves with `status == open`.

## 8. `admin_audit_logs/{logId}` — audit trail

| Field | Type | Notes |
| --- | --- | --- |
| `actorUid` | string | Admin or `system` |
| `action` | string | e.g. `admin.grant`, `admin_settings.update` |
| `targetType` | string \| null | e.g. `user`, `admin_settings` |
| `targetId` | string \| null | Target document id |
| `summary` | string \| null | Human-readable description |
| `createdAt` | timestamp | Server timestamp |

**Rules:** admin read only; every client write denied. Written exclusively by
Cloud Functions (Admin SDK bypasses rules).

## 9. `admin_settings/{settingId}` — trusted configuration

A small key/value document set for moderation policy, feature flags and the
one-time bootstrap marker (`admin_settings/bootstrap`).

| Field | Type | Notes |
| --- | --- | --- |
| `updatedBy` | string | Admin uid or `system` |
| `updatedAt` | timestamp | Server timestamp |
| … | any | Setting-specific fields |

**Rules:** admin read only; client writes denied. The
`auditAdminSettingsWrite` trigger records every write.

## 10. `rate_limits/{action}_{uid}` — backend counters

Fixed-window rate-limit documents written only by Cloud Functions using a
transaction.

| Field | Type | Notes |
| --- | --- | --- |
| `uid` | string | Caller uid |
| `action` | string | `property_write`, `verification_submit`, `account_delete`, `admin_action`, `admin_broadcast` |
| `count` | number | Requests in the current window |
| `windowStart` | timestamp | Start of the fixed window |
| `updatedAt` | timestamp | Server timestamp |

**Rules:** all client reads and writes denied. Limits enforced by the
callables: `property_write` 60/hour, `verification_submit` 10/hour,
`account_delete` 5/hour, `admin_action` 600/hour, `admin_broadcast` 30/hour.
Exceeding a limit throws `resource-exhausted`, which the client maps to
`rateLimited`.

## 11. `booking_requests/{requestId}` — reserved

Documented for Phase 3. Fields planned: `propertyId`, `renterId`, `ownerId`,
`propertyTitle`, `message`, `status`, `preferredMoveInDate`, `createdAt`,
`updatedAt`. **Rules currently deny all access.** Do not enable until the
workflow, notifications and rules are implemented together.

## 12. Cloud Functions (trusted backend, `asia-south1`)

| Callable / trigger | Access | Purpose |
| --- | --- | --- |
| `saveProperty` | owner | Create/update own listing; moderation reset |
| `deleteProperty` | owner | Delete own listing + Storage media |
| `moderateProperty` | admin | Approve/reject pending listings |
| `submitOwnerVerification` | owner | Submit/resubmit private verification docs |
| `reviewOwnerVerification` | admin | Approve/reject owner verification |
| `deleteMyAccount` | signed-in | Delete account, listings, files and Auth user (recent login required) |
| `broadcastNotification` | admin | In-app notification + FCM push to active users (max 5000 per run) |
| `setAdminClaim` | admin | Grant/revoke the `admin` custom claim |
| `bootstrapFirstAdmin` | one-time | Consume the bootstrap marker and grant first admin |
| `auditAdminSettingsWrite` | trigger | Audit `admin_settings` writes |

All callables verify authentication and role, enforce a fixed-window rate
limit, and write audit entries for moderation and account actions.

## 13. Cloud Storage layout

| Path | Contents | Max size |
| --- | --- | --- |
| `users/{uid}/profile/{file}` | Profile images (`jpeg`, `png`, `webp`) | 5 MB |
| `properties/{id}/images/{file}` | Listing images; active property owner write, public read | 5 MB |
| `properties/{id}/videos/{file}` | Listing videos; backend only | — |
| `verification_documents/{uid}/{file}` | KYC documents (`pdf`, images) | 10 MB |

Listing image writes use cross-service rules (`firestore.get` on
`properties/{id}`) to require an active signed-in owner. The `saveProperty`
callable re-validates every image URL before attaching it to a listing.
Client-side validation lives in `MediaValidator`; Storage rules enforce the
same limits and content types.

## 14. Data minimization

- No Aadhaar numbers, PAN numbers, bank details or payment data are collected
  in Phase 2. Verification documents are generic identity proofs stored
  privately.
- Verification documents are private and referenced by path only.
- Public profiles never contain email or phone.
- Notification bodies must not include phone numbers, addresses or booking
  notes; deep-link payloads should carry ids, not personal data.
