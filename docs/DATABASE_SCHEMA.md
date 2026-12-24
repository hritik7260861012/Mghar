# MGARH — Database Schema

The backend is **Supabase Postgres** with **Row Level Security** and Supabase
Storage. The source of truth is
[`supabase/migrations/0001_init.sql`](../supabase/migrations/0001_init.sql).
Models keep their historical camelCase map contract; datasources convert
`snake_case` columns to those keys with `supabase_mappers.dart`. All
timestamp columns are `timestamptz` with `now()` defaults (and
`set_updated_at` triggers where applicable).

## 1. Table map

```
profiles               private account (PK id = auth.users.id)
public_profiles        public display data (PK id = profiles.id)
properties             listings (PK id uuid)
favorites              saved listings (PK user_id, property_id)
owner_verifications    private KYC record (PK id = profiles.id)
property_reports       listing abuse reports
support_requests       support tickets
notifications          private per-user inbox
devices                device tokens (PK user_id, token_id)
admin_audit_logs       immutable audit trail
admin_settings         trusted configuration key/value
rate_limits            RPC fixed-window counters (PK id = action_uid)
booking_requests       reserved (Phase 3, deny-all RLS)
```

## 2. `profiles` — private account

`id` equals the Supabase Auth uid (`uuid`, FK to `auth.users(id)` on delete
cascade).

| Column | Type | Notes |
| --- | --- | --- |
| `id` | uuid | Auth uid |
| `full_name` | text | 2–80 characters |
| `email` | text | Derived from `auth.users` by `create_my_profile` |
| `phone` | text \| null | Optional, E.164 format |
| `role` | text | `renter` \| `owner` \| `admin` (admin only via dashboard SQL) |
| `preferred_language` | text | `en` \| `hi` |
| `profile_image_url` | text \| null | Public Storage URL |
| `account_status` | text | `active` \| `pendingVerification` \| `suspended` \| `deactivated` |
| `email_verified` | bool | Mirrors Auth; default false |
| `phone_verified` | bool | Default false |
| `created_at` / `updated_at` | timestamptz | `now()` |

**Access:** select self or admin. Update only own row. The
`profiles_protect_fields` trigger blocks client changes to `id`, `email`,
`role`, `account_status`, `email_verified`, `phone_verified` and `created_at`;
RLS blocks delete. Creation is only via `create_my_profile` (roles limited to
renter/owner; also inserts `public_profiles` atomically).

**Admin bootstrap:**

```sql
update public.profiles set role = 'admin' where email = 'admin@example.com';
```

Run from the SQL editor/dashboard so the guard trigger is bypassed.

## 3. `public_profiles` — public identity

| Column | Type | Notes |
| --- | --- | --- |
| `id` | uuid | PK, FK `profiles(id)` cascade |
| `display_name` | text | 2–80 characters |
| `role` | text | `renter` \| `owner` \| `admin` |
| `city` | text \| null | Optional |
| `profile_image_url` | text \| null | Public URL |
| `is_owner_verified` | bool | Server-managed (verification RPCs) |
| `created_at` / `updated_at` | timestamptz | `now()` |

**Access:** anyone may read (anon + authenticated). Self may update
`display_name`, `city`, `profile_image_url`, `updated_at`;
`public_profiles_protect_fields` blocks `id`, `role`, `is_owner_verified` and
`created_at`. Admin may delete. Insert only via `create_my_profile`. Email and
phone are never stored here.

## 4. `properties` — listings

| Column | Type | Notes |
| --- | --- | --- |
| `id` | uuid | PK, default `gen_random_uuid()` |
| `owner_id` | uuid | FK `profiles(id)` cascade |
| `title` | text | 5–120 |
| `description` | text | 20–4000 |
| `category` | text | `room` \| `pg` \| `flat` \| `hostel` |
| `city`, `state` | text | 2–80 |
| `locality` | text | 2–100 |
| `address_line` | text \| null | ≤ 200 |
| `landmark` | text \| null | ≤ 120 |
| `pin_code` | text \| null | `^[1-9][0-9]{5}$` |
| `latitude`, `longitude` | double \| null | Both-or-neither, ranges -90..90 / -180..180 |
| `monthly_rent` | integer | 100–10,000,000 |
| `deposit` | integer | 0–100,000,000 (default 0) |
| `furnishing` | text | `unfurnished` \| `semiFurnished` \| `furnished` |
| `image_urls` | text[] | ≤ 8 public URLs under `property-images/{id}/images/` |
| `status` | text | `draft` \| `pendingApproval` \| `approved` \| `rejected` \| `archived` \| `rented` |
| `is_featured` | bool | Admin/backend controlled, default false |
| `owner_verified` | bool | Synced from approved verification |
| `available_from` | timestamptz \| null | Optional |
| `created_at` / `updated_at` | timestamptz | `now()` |
| `published_at` | timestamptz \| null | Set on approval |
| `moderated_by` | uuid \| null | Admin uid |
| `moderated_at` | timestamptz \| null | Last moderation |
| `rejection_reason` | text \| null | Shown to owner |

**Access:** read allowed when `status = 'approved'` (public), or caller is the
owner or an admin. All client writes are denied; writes go through RPCs:

- `save_property(p_property_id uuid, p_property_data jsonb, p_submit_for_review boolean)`
  — active owner. Create requires null id and 0 images, returns
  `{propertyId, status}`. Update checks ownership and rejects edits while
  `pendingApproval`. Any other edit resets moderation fields and sets status to
  `draft` or `pendingApproval`. Server-managed fields can never be set by the
  caller. Validates all scalar ranges, optional coordinate pairs, PIN code and
  image URL prefix/HTTPS/≤ 700 chars/≤ 8 unique.
- `delete_property(p_property_id uuid)` — active owner; deletes the row and
  best-effort removes `property-images/{id}/...` rows; returns
  `{propertyId, deleted: true}`.
- `moderate_property(p_property_id uuid, p_decision text, p_reason text)` —
  admin; pending only. Approve sets `approved`, `published_at`, synced
  `owner_verified`; reject stores `rejection_reason`. Writes
  `admin_audit_logs` and notifies the owner.

**Indexes:** `owner_id`, `status`, `(status, is_featured)`, `city`, `category`,
`monthly_rent`.

### Search

Public search filters equality on `status` and optional `city`, `category`,
orders by `created_at` or `monthly_rent`, and applies free-text matching
(title/locality) client-side over the fetched page. Introduce a dedicated search
index if the catalogue grows.

## 5. `favorites`

| Column | Type | Notes |
| --- | --- | --- |
| `user_id` | uuid | FK `profiles(id)` cascade |
| `property_id` | uuid | FK `properties(id)` cascade |
| `property_title` | text \| null | Snapshot |
| `city` | text \| null | Snapshot |
| `cover_image_url` | text \| null | Snapshot |
| `monthly_rent` | integer \| null | Snapshot |
| `created_at` | timestamptz | `now()` |

Primary key `(user_id, property_id)`. **Access:** own rows only; insert/update/
delete require an active account. Realtime stream listens on `favorites`.

## 6. `owner_verifications` — private KYC

`id` equals the owner uid (FK `profiles(id)` cascade).

| Column | Type | Notes |
| --- | --- | --- |
| `status` | text | `pending` \| `approved` \| `rejected` |
| `document_paths` | text[] | 0–5 private object paths in `verification-documents` |
| `reviewer_uid` | uuid \| null | Admin uid |
| `review_notes` | text \| null | Internal notes |
| `submitted_at` | timestamptz | `now()` |
| `reviewed_at` | timestamptz \| null | |
| `updated_at` | timestamptz | `now()` |

**Access:** owner or admin select only; all client writes denied.

- `submit_owner_verification(p_document_paths text[])` — active owner, rate
  limited. 1–5 unique paths matching `{uid}/{file}` (file 1–120 chars,
  `[A-Za-z0-9._-]+`), each object must exist in `verification-documents`.
  Blocks pending/approved records, resets review fields, deletes previously
  attached docs that were removed, notifies owner, returns `{status: pending}`.
- `review_owner_verification(p_target_uid uuid, p_decision text, p_notes text)`
  — admin. Pending only; reject requires notes 3–500 chars. Updates
  `public_profiles.is_owner_verified` and `properties.owner_verified` for all
  owned listings, writes audit log and notifies the owner.

## 7. `property_reports`

| Column | Type | Notes |
| --- | --- | --- |
| `id` | uuid | PK |
| `property_id` | uuid | FK `properties(id)` cascade |
| `reporter_uid` | uuid | FK `profiles(id)` cascade |
| `reason` | text | 3–120 |
| `details` | text \| null | Optional |
| `status` | text | `open` \| `inReview` \| `resolved` \| `dismissed` |
| `created_at` / `updated_at` | timestamptz | `now()` |

**Access:** reporter or admin select; active signed-in users insert for
themselves with `status = 'open'`; admins update/delete. Index on `status`.

## 8. `support_requests`

| Column | Type | Notes |
| --- | --- | --- |
| `id` | uuid | PK |
| `uid` | uuid | FK `profiles(id)` cascade |
| `subject` | text | 4–120 |
| `message` | text | 10–2000 |
| `status` | text | `open` \| `inProgress` \| `resolved` \| `closed` |
| `created_at` / `updated_at` | timestamptz | `now()` |

**Access:** own or admin select; active user inserts own with `status = 'open'`;
admins update/delete.

## 9. `notifications`

| Column | Type | Notes |
| --- | --- | --- |
| `id` | uuid | PK |
| `user_id` | uuid | FK `profiles(id)` cascade |
| `title`, `body` | text | Never include private contact data |
| `type` | text | `system` \| `account` \| `property` \| `booking` \| `verification` \| `support` |
| `is_read` | bool | Default false; client may set true |
| `read_at` | timestamptz \| null | When read |
| `data` | jsonb | Small deep-link payload (e.g. `{propertyId, route}`) |
| `created_at` | timestamptz | `now()` |

**Access:** own or admin select; owner may only change read state
(`notifications_protect_fields` blocks other columns). Insert/delete are
server/RPC-only. Index on `(user_id, created_at desc)`. Included in Realtime
publication.

## 10. `devices`

Primary key `(user_id, token_id)`. `token_id` is the sanitized/truncated token
(`deviceDocumentId`); raw token is in `token`.

| Column | Type | Notes |
| --- | --- | --- |
| `user_id` | uuid | FK `profiles(id)` cascade |
| `token_id` | text | Sanitized key |
| `platform` | text | `android` \| `ios` \| `web` \| `other` |
| `token` | text | 20–4096 characters |
| `created_at` / `updated_at` | timestamptz | `now()` |

**Access:** owner read/delete; active owner insert/update. Remote push providers
are not configured on the free tier, so tokens are stored for future use while
in-app notifications are delivered through `notifications`.

## 11. `admin_audit_logs`

| Column | Type | Notes |
| --- | --- | --- |
| `id` | uuid | PK |
| `actor_uid` | uuid | Admin or user uid (no cascade, log persists) |
| `action` | text | e.g. `property.approve`, `property.reject`, `verification.approve`, `verification.reject`, `account.delete`, `notification.broadcast` |
| `target_type` | text \| null | `property`, `owner_verification`, `user`, `broadcast` |
| `target_id` | text \| null | Target id |
| `summary` | text \| null | Human-readable description |
| `created_at` | timestamptz | `now()` |

**Access:** admin select only; clients cannot write. Written by RPC helpers
(`write_audit`). Index on `created_at desc`.

## 12. `admin_settings`

Key/value configuration (`id text primary key`, `value jsonb`, `updated_by uuid`,
`updated_at timestamptz`). **Access:** admin select only; writes are
server/dashboard-only. Optional audit trigger for writes is not required by the
current app workflows.

## 13. `rate_limits`

| Column | Type | Notes |
| --- | --- | --- |
| `id` | text | PK, `${action}_${uid}` |
| `uid` | uuid | Caller uid |
| `action` | text | `property_write`, `verification_submit`, `account_delete`, `admin_action`, `admin_broadcast` |
| `count` | integer | Requests in current window |
| `window_start` | timestamptz | Fixed window start |
| `updated_at` | timestamptz | `now()` |

**Access:** all client reads/writes denied. Limits enforced inside RPCs via
`enforce_rate_limit`: `property_write` 60/hour, `verification_submit` 10/hour,
`account_delete` 5/hour, `admin_action` 600/hour, `admin_broadcast` 30/hour.
Exceeding raises SQLSTATE `MG429`, mapped by the client to `rateLimited`.
Index on `uid`.

## 14. `booking_requests` — reserved (Phase 3)

Columns: `id`, `property_id`, `renter_id`, `owner_id`, `property_title`,
`message`, `status` (`pending`/`accepted`/`declined`/`cancelled`/`completed`),
`preferred_move_in_date`, `created_at`, `updated_at`. RLS is enabled with **no
policies**, so all access is denied until the workflow is implemented.

## 15. RPC reference

| RPC | Access | Purpose |
| --- | --- | --- |
| `create_my_profile(p_full_name, p_role, p_preferred_language, p_phone, p_profile_image_url)` | signed-in | Atomic profile + public profile creation |
| `save_property(p_property_id, p_property_data, p_submit_for_review)` | active owner | Create/update listing |
| `delete_property(p_property_id)` | active owner | Delete listing + images |
| `moderate_property(p_property_id, p_decision, p_reason)` | admin | Approve/reject listing |
| `submit_owner_verification(p_document_paths)` | active owner | Submit verification docs |
| `review_owner_verification(p_target_uid, p_decision, p_notes)` | admin | Review verification |
| `delete_my_account()` | signed-in, recent login | Self-service account deletion (rows/files; `auth.users` via dashboard) |
| `broadcast_notification(p_title, p_body)` | admin | In-app notification to active users (max 5000) |

Internal helpers (`enforce_rate_limit`, `write_audit`, `notify_user`,
`require_*`, validation helpers) have `EXECUTE` revoked from client roles.
SQLSTATEs raised: `MG429` rate limited, `MG412` precondition failed, `MG410`
recent login required, `MG409` conflict, `MG404` not found, `MG403` permission
denied, `MG400` invalid input, `MG401` session invalid.

## 16. Storage layout

| Bucket | Path | Contents | Max size |
| --- | --- | --- | --- |
| `profile-images` | `{uid}/profile/{file}` | Profile images (public) | 5 MB |
| `property-images` | `{propertyId}/images/{file}` | Listing images (public) | 5 MB |
| `verification-documents` | `{uid}/{file}` | Private KYC docs | 10 MB |

Policies, MIME types (`jpeg`/`png`/`webp`, plus `pdf` for verification) and
ownership checks are defined in the migration. `save_property` re-validates
image URLs and `submit_owner_verification` re-validates document paths and
existence. Verification documents are never public; admins use signed URLs.

## 17. Data minimization

- No Aadhaar numbers, PAN numbers, bank details or payment data are collected.
- Verification documents are private and referenced by path only.
- Public profiles never contain email or phone.
- Notification bodies must not include phone numbers, addresses or booking
  notes; deep-link payloads carry ids/routes only.
