-- ============================================================================
-- MGARH Supabase schema migration (free tier friendly)
-- ============================================================================
-- Run this file once in the Supabase SQL editor (or `supabase db push`).
-- It creates:
--   * All client-visible tables and RLS policies (mirrors the old Firestore
--     rules, deny-by-default).
--   * Storage buckets and object policies for profile, listing and private
--     verification media.
--   * SECURITY DEFINER RPCs replacing the old Cloud Functions:
--       create_my_profile, save_property, delete_property, moderate_property,
--       submit_owner_verification, review_owner_verification,
--       delete_my_account, broadcast_notification
--
-- ONE-TIME DASHBOARD STEP:
--   Authentication > Providers > Email: disable "Confirm email" if you want
--   registration to immediately return a session on the free plan. With
--   "Confirm email" enabled Supabase returns no session on signUp and the app
--   shows a clear "verify your email" error.
--
-- BOOTSTRAP THE FIRST ADMIN (after registering the account normally):
--   update public.profiles set role = 'admin' where email = 'admin@example.com';
--   (Run from the SQL editor / service role, which bypasses the profile guard
--   trigger. The account must sign out and back in to pick up admin access.)
--
-- LIMITATION ON ACCOUNT DELETION:
--   `delete_my_account` removes every MGARH row and stored object for the
--   user. Deleting the row in auth.users requires the service role key, which
--   must never ship inside the app. The client signs out after the RPC, so the
--   account becomes permanently unusable in MGARH; remove the auth.users row
--   from the dashboard if you also want the email freed for re-registration.
-- ============================================================================

create extension if not exists pgcrypto;

-- ----------------------------------------------------------------------------
-- Tables
-- ----------------------------------------------------------------------------

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null check (char_length(full_name) between 2 and 80),
  email text not null check (char_length(email) <= 254),
  phone text,
  role text not null default 'renter'
    check (role in ('renter', 'owner', 'admin')),
  preferred_language text not null default 'en'
    check (preferred_language in ('en', 'hi')),
  profile_image_url text,
  account_status text not null default 'active'
    check (account_status in ('active', 'pendingVerification', 'suspended', 'deactivated')),
  email_verified boolean not null default false,
  phone_verified boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.public_profiles (
  id uuid primary key references public.profiles (id) on delete cascade,
  display_name text not null check (char_length(display_name) between 2 and 80),
  role text not null default 'renter'
    check (role in ('renter', 'owner', 'admin')),
  city text,
  profile_image_url text,
  is_owner_verified boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.properties (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  title text not null check (char_length(title) between 5 and 120),
  description text not null check (char_length(description) between 20 and 4000),
  category text not null check (category in ('room', 'pg', 'flat', 'hostel')),
  city text not null,
  state text not null,
  locality text not null,
  address_line text,
  landmark text,
  pin_code text check (pin_code is null or pin_code ~ '^[1-9][0-9]{5}$'),
  latitude double precision check (latitude is null or latitude between -90 and 90),
  longitude double precision check (longitude is null or longitude between -180 and 180),
  monthly_rent integer not null
    check (monthly_rent between 100 and 10000000),
  deposit integer not null default 0
    check (deposit between 0 and 100000000),
  furnishing text not null default 'unfurnished'
    check (furnishing in ('unfurnished', 'semiFurnished', 'furnished')),
  image_urls text[] not null default '{}'::text[]
    check (cardinality(image_urls) <= 8),
  status text not null default 'draft'
    check (status in ('draft', 'pendingApproval', 'approved', 'rejected', 'archived', 'rented')),
  is_featured boolean not null default false,
  owner_verified boolean not null default false,
  available_from timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  published_at timestamptz,
  moderated_by uuid,
  moderated_at timestamptz,
  rejection_reason text,
  check (
    (latitude is null and longitude is null)
    or (latitude is not null and longitude is not null)
  )
);

create index if not exists properties_owner_id_idx on public.properties (owner_id);
create index if not exists properties_status_idx on public.properties (status);
create index if not exists properties_status_featured_idx
  on public.properties (status, is_featured);
create index if not exists properties_city_idx on public.properties (city);
create index if not exists properties_category_idx on public.properties (category);
create index if not exists properties_monthly_rent_idx on public.properties (monthly_rent);

create table if not exists public.favorites (
  user_id uuid not null references public.profiles (id) on delete cascade,
  property_id uuid not null references public.properties (id) on delete cascade,
  property_title text,
  city text,
  cover_image_url text,
  monthly_rent integer,
  created_at timestamptz not null default now(),
  primary key (user_id, property_id)
);

create table if not exists public.owner_verifications (
  id uuid primary key references public.profiles (id) on delete cascade,
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected')),
  document_paths text[] not null default '{}'::text[]
    check (cardinality(document_paths) between 0 and 5),
  reviewer_uid uuid,
  review_notes text,
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz,
  updated_at timestamptz not null default now()
);

create table if not exists public.property_reports (
  id uuid primary key default gen_random_uuid(),
  property_id uuid not null references public.properties (id) on delete cascade,
  reporter_uid uuid not null references public.profiles (id) on delete cascade,
  reason text not null check (char_length(reason) between 3 and 120),
  details text,
  status text not null default 'open'
    check (status in ('open', 'inReview', 'resolved', 'dismissed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists property_reports_status_idx
  on public.property_reports (status);

create table if not exists public.support_requests (
  id uuid primary key default gen_random_uuid(),
  uid uuid not null references public.profiles (id) on delete cascade,
  subject text not null check (char_length(subject) between 4 and 120),
  message text not null check (char_length(message) between 10 and 2000),
  status text not null default 'open'
    check (status in ('open', 'inProgress', 'resolved', 'closed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  title text not null,
  body text not null,
  type text not null default 'system'
    check (type in ('system', 'account', 'property', 'booking', 'verification', 'support')),
  is_read boolean not null default false,
  read_at timestamptz,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists notifications_user_created_idx
  on public.notifications (user_id, created_at desc);

create table if not exists public.devices (
  user_id uuid not null references public.profiles (id) on delete cascade,
  token_id text not null,
  platform text not null
    check (platform in ('android', 'ios', 'web', 'other')),
  token text not null check (char_length(token) between 20 and 4096),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, token_id)
);

create table if not exists public.admin_audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_uid uuid not null,
  action text not null,
  target_type text,
  target_id text,
  summary text,
  created_at timestamptz not null default now()
);

create index if not exists admin_audit_logs_created_idx
  on public.admin_audit_logs (created_at desc);

create table if not exists public.admin_settings (
  id text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_by uuid,
  updated_at timestamptz not null default now()
);

create table if not exists public.rate_limits (
  id text primary key,
  uid uuid not null,
  action text not null,
  count integer not null check (count >= 0),
  window_start timestamptz not null,
  updated_at timestamptz not null default now()
);

create index if not exists rate_limits_uid_idx on public.rate_limits (uid);

create table if not exists public.booking_requests (
  id uuid primary key default gen_random_uuid(),
  property_id uuid references public.properties (id) on delete cascade,
  renter_id uuid references public.profiles (id) on delete cascade,
  owner_id uuid references public.profiles (id) on delete cascade,
  property_title text,
  message text,
  status text not null default 'pending'
    check (status in ('pending', 'accepted', 'declined', 'cancelled', 'completed')),
  preferred_move_in_date timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);


-- ----------------------------------------------------------------------------
-- Shared trigger functions
-- ----------------------------------------------------------------------------

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function public.protect_profile_fields()
returns trigger
language plpgsql
as $$
begin
  if current_user::text not in ('postgres', 'service_role', 'supabase_admin') then
    if new.id is distinct from old.id
      or new.email is distinct from old.email
      or new.role is distinct from old.role
      or new.account_status is distinct from old.account_status
      or new.email_verified is distinct from old.email_verified
      or new.phone_verified is distinct from old.phone_verified
      or new.created_at is distinct from old.created_at then
      raise exception 'Those profile fields are managed by the server.'
        using errcode = 'MG403';
    end if;
  end if;
  return new;
end;
$$;

create or replace function public.protect_public_profile_fields()
returns trigger
language plpgsql
as $$
begin
  if current_user::text not in ('postgres', 'service_role', 'supabase_admin') then
    if new.id is distinct from old.id
      or new.role is distinct from old.role
      or new.is_owner_verified is distinct from old.is_owner_verified
      or new.created_at is distinct from old.created_at then
      raise exception 'Those public profile fields are managed by the server.'
        using errcode = 'MG403';
    end if;
  end if;
  return new;
end;
$$;

create or replace function public.protect_notification_fields()
returns trigger
language plpgsql
as $$
begin
  if current_user::text not in ('postgres', 'service_role', 'supabase_admin') then
    if new.id is distinct from old.id
      or new.user_id is distinct from old.user_id
      or new.title is distinct from old.title
      or new.body is distinct from old.body
      or new.type is distinct from old.type
      or new.data is distinct from old.data
      or new.created_at is distinct from old.created_at then
      raise exception 'Only read state can be changed on notifications.'
        using errcode = 'MG403';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();
drop trigger if exists profiles_protect_fields on public.profiles;
create trigger profiles_protect_fields
  before update on public.profiles
  for each row execute function public.protect_profile_fields();

drop trigger if exists public_profiles_set_updated_at on public.public_profiles;
create trigger public_profiles_set_updated_at
  before update on public.public_profiles
  for each row execute function public.set_updated_at();
drop trigger if exists public_profiles_protect_fields on public.public_profiles;
create trigger public_profiles_protect_fields
  before update on public.public_profiles
  for each row execute function public.protect_public_profile_fields();

drop trigger if exists properties_set_updated_at on public.properties;
create trigger properties_set_updated_at
  before update on public.properties
  for each row execute function public.set_updated_at();

drop trigger if exists devices_set_updated_at on public.devices;
create trigger devices_set_updated_at
  before update on public.devices
  for each row execute function public.set_updated_at();

drop trigger if exists owner_verifications_set_updated_at on public.owner_verifications;
create trigger owner_verifications_set_updated_at
  before update on public.owner_verifications
  for each row execute function public.set_updated_at();

drop trigger if exists property_reports_set_updated_at on public.property_reports;
create trigger property_reports_set_updated_at
  before update on public.property_reports
  for each row execute function public.set_updated_at();

drop trigger if exists support_requests_set_updated_at on public.support_requests;
create trigger support_requests_set_updated_at
  before update on public.support_requests
  for each row execute function public.set_updated_at();

drop trigger if exists admin_settings_set_updated_at on public.admin_settings;
create trigger admin_settings_set_updated_at
  before update on public.admin_settings
  for each row execute function public.set_updated_at();

drop trigger if exists notifications_protect_fields on public.notifications;
create trigger notifications_protect_fields
  before update on public.notifications
  for each row execute function public.protect_notification_fields();

-- ----------------------------------------------------------------------------
-- Internal JSON validation helpers for the RPC workflows below
-- ----------------------------------------------------------------------------

create or replace function public.mg_trimmed_text(value jsonb)
returns text
language sql
immutable
as $$
  select case
    when value is not null and jsonb_typeof(value) = 'string'
      then btrim(value #>> '{}')
    else ''
  end;
$$;

create or replace function public.mg_require_text(
  value jsonb,
  field_name text,
  min_length integer,
  max_length integer
)
returns text
language plpgsql
immutable
as $$
declare
  v_text text;
begin
  if value is null or jsonb_typeof(value) <> 'string' then
    raise exception '% is invalid.', field_name using errcode = 'MG400';
  end if;
  v_text := btrim(value #>> '{}');
  if char_length(v_text) < min_length or char_length(v_text) > max_length then
    raise exception '% is invalid.', field_name using errcode = 'MG400';
  end if;
  return v_text;
end;
$$;

create or replace function public.mg_optional_text(
  value jsonb,
  field_name text,
  max_length integer
)
returns text
language plpgsql
immutable
as $$
declare
  v_text text;
begin
  v_text := public.mg_trimmed_text(value);
  if v_text = '' then
    return null;
  end if;
  if char_length(v_text) > max_length then
    raise exception '% is invalid.', field_name using errcode = 'MG400';
  end if;
  return v_text;
end;
$$;

create or replace function public.mg_require_one_of(
  value jsonb,
  field_name text,
  allowed text[]
)
returns text
language plpgsql
immutable
as $$
declare
  v_text text;
begin
  v_text := public.mg_trimmed_text(value);
  if not (v_text = any (allowed)) then
    raise exception '% is invalid.', field_name using errcode = 'MG400';
  end if;
  return v_text;
end;
$$;

create or replace function public.mg_require_int(
  value jsonb,
  field_name text,
  min_value integer,
  max_value integer
)
returns integer
language plpgsql
immutable
as $$
declare
  v_text text;
  v_num numeric;
begin
  if value is null then
    raise exception '% is invalid.', field_name using errcode = 'MG400';
  end if;
  if jsonb_typeof(value) = 'number' then
    v_num := (value #>> '{}')::numeric;
  elsif jsonb_typeof(value) = 'string'
    and btrim(value #>> '{}') ~ '^-?[0-9]+(\.[0-9]+)?$' then
    v_num := btrim(value #>> '{}')::numeric;
  else
    raise exception '% is invalid.', field_name using errcode = 'MG400';
  end if;
  if v_num <> trunc(v_num)
    or v_num < min_value
    or v_num > max_value then
    raise exception '% is invalid.', field_name using errcode = 'MG400';
  end if;
  return v_num::integer;
end;
$$;

create or replace function public.mg_optional_coordinate(
  value jsonb,
  field_name text,
  min_value numeric,
  max_value numeric
)
returns double precision
language plpgsql
immutable
as $$
declare
  v_text text;
  v_num numeric;
begin
  if value is null or jsonb_typeof(value) = 'null' then
    return null;
  elsif jsonb_typeof(value) = 'string' then
    v_text := btrim(value #>> '{}');
    if v_text = '' then
      return null;
    end if;
  elsif jsonb_typeof(value) = 'number' then
    v_text := value #>> '{}';
  else
    raise exception '% is invalid.', field_name using errcode = 'MG400';
  end if;
  begin
    v_num := v_text::numeric;
  exception
    when others then
      raise exception '% is invalid.', field_name using errcode = 'MG400';
  end;
  if v_num < min_value or v_num > max_value then
    raise exception '% is invalid.', field_name using errcode = 'MG400';
  end if;
  return v_num::double precision;
end;
$$;

create or replace function public.mg_require_string_list(
  value jsonb,
  field_name text,
  min_items integer,
  max_items integer,
  max_item_length integer
)
returns text[]
language plpgsql
immutable
as $$
declare
  v_items text[] := '{}'::text[];
  v_item jsonb;
  v_text text;
begin
  if value is null or jsonb_typeof(value) <> 'array' then
    raise exception '% is invalid.', field_name using errcode = 'MG400';
  end if;
  if jsonb_array_length(value) < min_items
    or jsonb_array_length(value) > max_items then
    raise exception '% is invalid.', field_name using errcode = 'MG400';
  end if;
  for v_item in select jsonb_array_elements(value) loop
    if jsonb_typeof(v_item) <> 'string' then
      raise exception '% is invalid.', field_name using errcode = 'MG400';
    end if;
    v_text := btrim(v_item #>> '{}');
    if char_length(v_text) = 0 or char_length(v_text) > max_item_length then
      raise exception '% is invalid.', field_name using errcode = 'MG400';
    end if;
    v_items := array_append(v_items, v_text);
  end loop;
  if (select count(distinct x) from unnest(v_items) as x)
      <> coalesce(array_length(v_items, 1), 0) then
    raise exception '% contains duplicates.', field_name using errcode = 'MG400';
  end if;
  return v_items;
end;
$$;

create or replace function public.mg_is_valid_property_image_url(
  url text,
  property_id text
)
returns boolean
language plpgsql
immutable
as $$
declare
  v_lower text;
  v_plain text;
  v_encoded text;
begin
  if url is null or url not like 'https://%' or char_length(url) > 700 then
    return false;
  end if;
  v_lower := lower(url);
  v_plain := lower(
    '/storage/v1/object/public/property-images/' || property_id || '/images/'
  );
  v_encoded := lower(
    '/storage%2fv1%2fobject%2fpublic%2fproperty-images%2f'
      || property_id || '%2fimages%2f'
  );
  return position(v_plain in v_lower) > 0
    or position(v_encoded in v_lower) > 0;
end;
$$;

create or replace function public.mg_is_valid_document_path(
  path text,
  uid text
)
returns boolean
language plpgsql
immutable
as $$
declare
  v_prefix text;
  v_file_name text;
begin
  v_prefix := uid || '/';
  if path is null or position(v_prefix in path) <> 1 then
    return false;
  end if;
  v_file_name := substr(path, char_length(v_prefix) + 1);
  if char_length(v_file_name) = 0 or char_length(v_file_name) > 120 then
    return false;
  end if;
  if v_file_name = '.' or v_file_name = '..' then
    return false;
  end if;
  return v_file_name ~ '^[A-Za-z0-9._-]+$';
end;
$$;


-- ----------------------------------------------------------------------------
-- Access helpers, rate limiting and server-side side effects
-- ----------------------------------------------------------------------------

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  );
$$;

create or replace function public.is_active_user()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid() and p.account_status = 'active'
  );
$$;

create or replace function public.is_active_owner()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.role = 'owner'
      and p.account_status = 'active'
  );
$$;

create or replace function public.owns_property(p_property_id text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select auth.uid() is not null
    and exists (
      select 1
      from public.properties p
      where p.id::text = p_property_id and p.owner_id = auth.uid()
    );
$$;

create or replace function public.require_signed_in()
returns uuid
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Sign in before calling this function.'
      using errcode = 'MG401';
  end if;
  return v_uid;
end;
$$;

create or replace function public.require_admin()
returns uuid
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_uid uuid;
begin
  v_uid := public.require_signed_in();
  if not public.is_admin() then
    raise exception 'Administrator role required.' using errcode = 'MG403';
  end if;
  return v_uid;
end;
$$;

create or replace function public.require_active_user()
returns uuid
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_uid uuid;
  v_status text;
begin
  v_uid := public.require_signed_in();
  select p.account_status into v_status
  from public.profiles p
  where p.id = v_uid;
  if not found then
    raise exception 'Account profile is missing.' using errcode = 'MG403';
  end if;
  if v_status <> 'active' then
    raise exception 'Account is not active.' using errcode = 'MG403';
  end if;
  return v_uid;
end;
$$;

create or replace function public.require_owner()
returns uuid
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_uid uuid;
  v_role text;
begin
  v_uid := public.require_active_user();
  select p.role into v_role from public.profiles p where p.id = v_uid;
  if v_role is distinct from 'owner' then
    raise exception 'Owner account required.' using errcode = 'MG403';
  end if;
  return v_uid;
end;
$$;

create or replace function public.enforce_rate_limit(
  p_uid uuid,
  p_action text,
  p_window_seconds integer,
  p_max integer
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id text := p_action || '_' || p_uid::text;
  v_count integer;
  v_window_start timestamptz;
  v_now timestamptz := now();
begin
  select r.count, r.window_start
    into v_count, v_window_start
  from public.rate_limits r
  where r.id = v_id
  for update;

  if not found
    or v_now - v_window_start >= make_interval(secs => p_window_seconds) then
    insert into public.rate_limits (id, uid, action, count, window_start, updated_at)
    values (v_id, p_uid, p_action, 1, v_now, v_now)
    on conflict (id) do update
      set uid = excluded.uid,
          action = excluded.action,
          count = 1,
          window_start = excluded.window_start,
          updated_at = excluded.updated_at;
    return;
  end if;

  if v_count >= p_max then
    raise exception 'Too many requests. Please wait and try again.'
      using errcode = 'MG429';
  end if;

  update public.rate_limits
    set count = count + 1, updated_at = v_now
  where id = v_id;
end;
$$;

create or replace function public.write_audit(
  p_actor_uid uuid,
  p_action text,
  p_target_type text,
  p_target_id text,
  p_summary text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.admin_audit_logs
    (actor_uid, action, target_type, target_id, summary, created_at)
  values
    (p_actor_uid, p_action, p_target_type, p_target_id, p_summary, now());
end;
$$;

create or replace function public.notify_user(
  p_user_id uuid,
  p_title text,
  p_body text,
  p_type text,
  p_data jsonb
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.notifications
    (user_id, title, body, type, is_read, data, created_at)
  values
    (p_user_id, p_title, p_body, p_type, false,
     coalesce(p_data, '{}'::jsonb), now());
end;
$$;

-- ----------------------------------------------------------------------------
-- RPC: create_my_profile
-- ----------------------------------------------------------------------------

create or replace function public.create_my_profile(
  p_full_name text,
  p_role text default 'renter',
  p_preferred_language text default 'en',
  p_phone text default null,
  p_profile_image_url text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid;
  v_full_name text;
  v_role text;
  v_language text;
  v_phone text;
  v_image text;
  v_email text;
begin
  v_uid := public.require_signed_in();

  v_full_name := btrim(coalesce(p_full_name, ''));
  if char_length(v_full_name) < 2 or char_length(v_full_name) > 80 then
    raise exception 'fullName is invalid.' using errcode = 'MG400';
  end if;

  v_role := lower(btrim(coalesce(p_role, 'renter')));
  if v_role not in ('renter', 'owner') then
    raise exception 'role is invalid.' using errcode = 'MG400';
  end if;

  v_language := nullif(btrim(coalesce(p_preferred_language, '')), '');
  if v_language is null then
    v_language := 'en';
  end if;
  if v_language not in ('en', 'hi') then
    raise exception 'preferredLanguage is invalid.' using errcode = 'MG400';
  end if;

  v_phone := nullif(btrim(coalesce(p_phone, '')), '');
  if v_phone is not null and char_length(v_phone) > 20 then
    raise exception 'phone is invalid.' using errcode = 'MG400';
  end if;

  v_image := nullif(btrim(coalesce(p_profile_image_url, '')), '');

  select lower(btrim(coalesce(u.email, '')))
    into v_email
  from auth.users u
  where u.id = v_uid;
  if char_length(coalesce(v_email, '')) = 0 or char_length(v_email) > 254 then
    raise exception 'email is invalid.' using errcode = 'MG400';
  end if;

  if exists (select 1 from public.profiles p where p.id = v_uid) then
    raise exception 'Profile already exists.' using errcode = 'MG409';
  end if;

  insert into public.profiles
    (id, full_name, email, phone, role, preferred_language,
     profile_image_url, account_status, email_verified, phone_verified,
     created_at, updated_at)
  values
    (v_uid, v_full_name, v_email, v_phone, v_role, v_language,
     v_image, 'active', false, false, now(), now());

  insert into public.public_profiles
    (id, display_name, role, profile_image_url, is_owner_verified,
     created_at, updated_at)
  values
    (v_uid, v_full_name, v_role, v_image, false, now(), now());

  return jsonb_build_object('uid', v_uid::text);
end;
$$;

-- ----------------------------------------------------------------------------
-- RPC: save_property
-- ----------------------------------------------------------------------------

create or replace function public.save_property(
  p_property_id uuid default null,
  p_property_data jsonb default '{}'::jsonb,
  p_submit_for_review boolean default false
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid;
  v_submit boolean := coalesce(p_submit_for_review, false);
  v_data jsonb := coalesce(p_property_data, '{}'::jsonb);
  v_target_id_text text;
  v_title text;
  v_description text;
  v_category text;
  v_city text;
  v_state text;
  v_locality text;
  v_address text;
  v_landmark text;
  v_pin text;
  v_rent integer;
  v_deposit integer;
  v_deposit_raw jsonb;
  v_furnishing text;
  v_latitude double precision;
  v_longitude double precision;
  v_images_raw jsonb;
  v_item jsonb;
  v_url text;
  v_images text[] := '{}'::text[];
  v_available_from timestamptz;
  v_available_text text;
  v_status text;
  v_owner uuid;
  v_current_status text;
  v_new_id uuid;
begin
  v_uid := public.require_owner();
  perform public.enforce_rate_limit(v_uid, 'property_write', 3600, 60);

  v_target_id_text := coalesce(p_property_id::text, '');

  v_title := public.mg_require_text(v_data -> 'title', 'title', 5, 120);
  v_description := public.mg_require_text(
    v_data -> 'description', 'description', 20, 4000
  );
  v_category := public.mg_require_one_of(
    v_data -> 'category', 'category',
    array['room', 'pg', 'flat', 'hostel']
  );
  v_city := public.mg_require_text(v_data -> 'city', 'city', 2, 80);
  v_state := public.mg_require_text(v_data -> 'state', 'state', 2, 80);
  v_locality := public.mg_require_text(
    v_data -> 'locality', 'locality', 2, 100
  );
  v_address := public.mg_optional_text(
    v_data -> 'addressLine', 'addressLine', 200
  );
  v_landmark := public.mg_optional_text(
    v_data -> 'landmark', 'landmark', 120
  );
  v_pin := public.mg_optional_text(v_data -> 'pinCode', 'pinCode', 6);
  if v_pin is not null and v_pin !~ '^[1-9][0-9]{5}$' then
    raise exception 'pinCode is invalid.' using errcode = 'MG400';
  end if;

  v_rent := public.mg_require_int(
    v_data -> 'monthlyRent', 'monthlyRent', 100, 10000000
  );
  v_deposit_raw := v_data -> 'deposit';
  if v_deposit_raw is null or jsonb_typeof(v_deposit_raw) = 'null' then
    v_deposit_raw := '0'::jsonb;
  end if;
  v_deposit := public.mg_require_int(
    v_deposit_raw, 'deposit', 0, 100000000
  );

  v_furnishing := public.mg_require_one_of(
    v_data -> 'furnishing', 'furnishing',
    array['unfurnished', 'semiFurnished', 'furnished']
  );

  v_latitude := public.mg_optional_coordinate(
    v_data -> 'latitude', 'latitude', -90, 90
  );
  v_longitude := public.mg_optional_coordinate(
    v_data -> 'longitude', 'longitude', -180, 180
  );
  if (v_latitude is null) <> (v_longitude is null) then
    raise exception 'Both latitude and longitude are required together.'
      using errcode = 'MG400';
  end if;

  v_images_raw := v_data -> 'imageUrls';
  if v_images_raw is null
    or jsonb_typeof(v_images_raw) = 'null'
    or jsonb_typeof(v_images_raw) <> 'array' then
    v_images_raw := '[]'::jsonb;
  end if;
  if jsonb_array_length(v_images_raw) > 8 then
    raise exception 'Too many images.' using errcode = 'MG400';
  end if;
  for v_item in select jsonb_array_elements(v_images_raw) loop
    if jsonb_typeof(v_item) = 'string' then
      v_url := btrim(v_item #>> '{}');
    else
      v_url := '';
    end if;
    if not public.mg_is_valid_property_image_url(v_url, v_target_id_text) then
      raise exception 'imageUrls is invalid.' using errcode = 'MG400';
    end if;
    v_images := array_append(v_images, v_url);
  end loop;
  if (select count(distinct x) from unnest(v_images) as x)
      <> coalesce(array_length(v_images, 1), 0) then
    raise exception 'Duplicate images are not allowed.' using errcode = 'MG400';
  end if;

  v_available_from := null;
  if v_data ? 'availableFrom'
    and jsonb_typeof(v_data -> 'availableFrom') = 'string' then
    v_available_text := btrim(v_data ->> 'availableFrom');
    if v_available_text <> '' then
      begin
        v_available_from := v_available_text::timestamptz;
      exception
        when others then
          raise exception 'availableFrom is invalid.' using errcode = 'MG400';
      end;
    end if;
  end if;

  if p_property_id is null then
    if coalesce(array_length(v_images, 1), 0) > 0 then
      raise exception 'Create the draft before uploading listing images.'
        using errcode = 'MG400';
    end if;
    v_new_id := gen_random_uuid();
    v_status := case when v_submit then 'pendingApproval' else 'draft' end;
    insert into public.properties
      (id, owner_id, title, description, category, city, state, locality,
       address_line, landmark, pin_code, latitude, longitude, monthly_rent,
       deposit, furnishing, image_urls, status, is_featured, owner_verified,
       available_from, created_at, updated_at, published_at, moderated_by,
       moderated_at, rejection_reason)
    values
      (v_new_id, v_uid, v_title, v_description, v_category, v_city, v_state,
       v_locality, v_address, v_landmark, v_pin, v_latitude, v_longitude,
       v_rent, v_deposit, v_furnishing, v_images, v_status, false, false,
       v_available_from, now(), now(), null, null, null, null);
    return jsonb_build_object(
      'propertyId', v_new_id::text,
      'status', v_status
    );
  end if;

  select p.owner_id, p.status
    into v_owner, v_current_status
  from public.properties p
  where p.id = p_property_id
  for update;
  if not found then
    raise exception 'Property not found.' using errcode = 'MG404';
  end if;
  if v_owner <> v_uid then
    raise exception 'You can only edit your own properties.'
      using errcode = 'MG403';
  end if;
  if v_current_status = 'pendingApproval' then
    raise exception 'This listing is under review and cannot be edited right now.'
      using errcode = 'MG412';
  end if;

  v_status := case when v_submit then 'pendingApproval' else 'draft' end;
  update public.properties p
    set title = v_title,
        description = v_description,
        category = v_category,
        city = v_city,
        state = v_state,
        locality = v_locality,
        address_line = v_address,
        landmark = v_landmark,
        pin_code = v_pin,
        latitude = v_latitude,
        longitude = v_longitude,
        monthly_rent = v_rent,
        deposit = v_deposit,
        furnishing = v_furnishing,
        image_urls = v_images,
        available_from = v_available_from,
        status = v_status,
        updated_at = now(),
        published_at = null,
        moderated_by = null,
        moderated_at = null,
        rejection_reason = null
  where p.id = p_property_id;

  return jsonb_build_object('propertyId', p_property_id::text, 'status', v_status);
end;
$$;

-- ----------------------------------------------------------------------------
-- RPC: delete_property
-- ----------------------------------------------------------------------------

create or replace function public.delete_property(p_property_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, storage
as $$
declare
  v_uid uuid;
  v_owner uuid;
begin
  v_uid := public.require_owner();
  perform public.enforce_rate_limit(v_uid, 'property_write', 3600, 60);

  if p_property_id is null then
    raise exception 'propertyId is invalid.' using errcode = 'MG400';
  end if;

  select p.owner_id into v_owner
  from public.properties p
  where p.id = p_property_id
  for update;
  if not found then
    raise exception 'Property not found.' using errcode = 'MG404';
  end if;
  if v_owner <> v_uid then
    raise exception 'You can only delete your own properties.'
      using errcode = 'MG403';
  end if;

  begin
    delete from storage.objects o
    where o.bucket_id = 'property-images'
      and o.name like p_property_id::text || '/%';
  exception
    when others then null;
  end;

  delete from public.properties p where p.id = p_property_id;

  return jsonb_build_object(
    'propertyId', p_property_id::text,
    'deleted', true
  );
end;
$$;

-- ----------------------------------------------------------------------------
-- RPC: moderate_property
-- ----------------------------------------------------------------------------

create or replace function public.moderate_property(
  p_property_id uuid,
  p_decision text,
  p_reason text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_admin uuid;
  v_decision text;
  v_reason text;
  v_owner uuid;
  v_title text;
  v_current_status text;
  v_approved boolean;
  v_owner_verified boolean := false;
  v_status text;
begin
  v_admin := public.require_admin();
  perform public.enforce_rate_limit(v_admin, 'admin_action', 3600, 600);

  if p_property_id is null then
    raise exception 'propertyId is invalid.' using errcode = 'MG400';
  end if;

  v_decision := btrim(coalesce(p_decision, ''));
  if v_decision not in ('approve', 'reject') then
    raise exception 'decision must be approve or reject.'
      using errcode = 'MG400';
  end if;

  v_reason := nullif(btrim(coalesce(p_reason, '')), '');
  if v_reason is not null
    and (char_length(v_reason) < 3 or char_length(v_reason) > 500) then
    raise exception 'reason is invalid.' using errcode = 'MG400';
  end if;

  select p.owner_id, coalesce(nullif(p.title, ''), 'Listing'), p.status
    into v_owner, v_title, v_current_status
  from public.properties p
  where p.id = p_property_id
  for update;
  if not found then
    raise exception 'Property not found.' using errcode = 'MG404';
  end if;
  if v_current_status <> 'pendingApproval' then
    raise exception 'Only listings pending approval can be moderated.'
      using errcode = 'MG412';
  end if;

  v_approved := v_decision = 'approve';

  if v_approved then
    select exists (
      select 1
      from public.owner_verifications v
      where v.id = v_owner and v.status = 'approved'
    ) into v_owner_verified;

    update public.properties p
      set status = 'approved',
          published_at = now(),
          updated_at = now(),
          moderated_by = v_admin,
          moderated_at = now(),
          rejection_reason = null,
          owner_verified = v_owner_verified
    where p.id = p_property_id;
    v_status := 'approved';
  else
    update public.properties p
      set status = 'rejected',
          updated_at = now(),
          moderated_by = v_admin,
          moderated_at = now(),
          rejection_reason = v_reason
    where p.id = p_property_id;
    v_status := 'rejected';
  end if;

  perform public.write_audit(
    v_admin,
    case when v_approved then 'property.approve' else 'property.reject' end,
    'property',
    p_property_id::text,
    case
      when v_approved then format(
        'Approved listing "%s" (%s).', v_title, p_property_id::text
      )
      else format(
        'Rejected listing "%s" (%s).', v_title, p_property_id::text
      )
    end
  );

  if v_owner is not null then
    perform public.notify_user(
      v_owner,
      case when v_approved then 'Listing approved' else 'Listing needs changes' end,
      case
        when v_approved then
          format('"%s" is now live on MGARH.', v_title)
        when v_reason is not null then
          format('"%s" was not approved. Reason: %s', v_title, v_reason)
        else
          format(
            '"%s" was not approved. Edit and resubmit it for review.',
            v_title
          )
      end,
      'property',
      jsonb_build_object(
        'propertyId', p_property_id::text,
        'route', '/owner/properties'
      )
    );
  end if;

  return jsonb_build_object(
    'propertyId', p_property_id::text,
    'status', v_status
  );
end;
$$;


-- ----------------------------------------------------------------------------
-- RPC: submit_owner_verification
-- ----------------------------------------------------------------------------

create or replace function public.submit_owner_verification(
  p_document_paths text[]
)
returns jsonb
language plpgsql
security definer
set search_path = public, storage
as $$
declare
  v_uid uuid;
  v_paths text[] := '{}'::text[];
  v_path text;
  v_clean text;
  v_previous_paths text[] := '{}'::text[];
  v_removed text[];
  v_existing_status text;
begin
  v_uid := public.require_owner();
  perform public.enforce_rate_limit(v_uid, 'verification_submit', 3600, 10);

  if p_document_paths is null
    or coalesce(array_length(p_document_paths, 1), 0) < 1
    or coalesce(array_length(p_document_paths, 1), 0) > 5 then
    raise exception 'documentPaths is invalid.' using errcode = 'MG400';
  end if;

  foreach v_path in array p_document_paths loop
    v_clean := btrim(coalesce(v_path, ''));
    if char_length(v_clean) = 0 or char_length(v_clean) > 300 then
      raise exception 'documentPaths is invalid.' using errcode = 'MG400';
    end if;
    if v_clean = any (v_paths) then
      raise exception 'documentPaths contains duplicates.'
        using errcode = 'MG400';
    end if;
    if not public.mg_is_valid_document_path(v_clean, v_uid::text) then
      raise exception 'documentPaths is invalid.' using errcode = 'MG400';
    end if;
    v_paths := array_append(v_paths, v_clean);
  end loop;

  foreach v_path in array v_paths loop
    if not exists (
      select 1
      from storage.objects o
      where o.bucket_id = 'verification-documents' and o.name = v_path
    ) then
      raise exception 'One or more verification documents could not be found.'
        using errcode = 'MG400';
    end if;
  end loop;

  select v.status, coalesce(v.document_paths, '{}'::text[])
    into v_existing_status, v_previous_paths
  from public.owner_verifications v
  where v.id = v_uid
  for update;

  if found then
    if v_existing_status = 'pending' then
      raise exception 'Your verification is already under review.'
        using errcode = 'MG412';
    end if;
    if v_existing_status = 'approved' then
      raise exception 'Your owner verification is already approved.'
        using errcode = 'MG412';
    end if;
  else
    v_previous_paths := '{}'::text[];
  end if;

  insert into public.owner_verifications
    (id, status, document_paths, submitted_at, reviewed_at, reviewer_uid,
     review_notes, updated_at)
  values
    (v_uid, 'pending', v_paths, now(), null, null, null, now())
  on conflict (id) do update
    set status = 'pending',
        document_paths = excluded.document_paths,
        submitted_at = excluded.submitted_at,
        reviewed_at = null,
        reviewer_uid = null,
        review_notes = null,
        updated_at = excluded.updated_at;

  v_removed := array(
    select p from unnest(v_previous_paths) as p
    except
    select p from unnest(v_paths) as p
  );
  if coalesce(array_length(v_removed, 1), 0) > 0 then
    begin
      delete from storage.objects o
      where o.bucket_id = 'verification-documents'
        and o.name = any (v_removed);
    exception
      when others then null;
    end;
  end if;

  perform public.notify_user(
    v_uid,
    'Verification submitted',
    'Our team will review your owner verification documents.',
    'verification',
    jsonb_build_object('route', '/owner/verification')
  );

  return jsonb_build_object('status', 'pending');
end;
$$;

-- ----------------------------------------------------------------------------
-- RPC: review_owner_verification
-- ----------------------------------------------------------------------------

create or replace function public.review_owner_verification(
  p_target_uid uuid,
  p_decision text,
  p_notes text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_admin uuid;
  v_decision text;
  v_notes text;
  v_current_status text;
  v_approved boolean;
  v_status text;
begin
  v_admin := public.require_admin();
  perform public.enforce_rate_limit(v_admin, 'admin_action', 3600, 600);

  if p_target_uid is null then
    raise exception 'uid is invalid.' using errcode = 'MG400';
  end if;

  v_decision := btrim(coalesce(p_decision, ''));
  if v_decision not in ('approve', 'reject') then
    raise exception 'decision must be approve or reject.'
      using errcode = 'MG400';
  end if;

  v_notes := nullif(btrim(coalesce(p_notes, '')), '');
  if v_notes is not null and char_length(v_notes) > 500 then
    raise exception 'notes is invalid.' using errcode = 'MG400';
  end if;
  if v_decision = 'reject'
    and (v_notes is null or char_length(v_notes) < 3) then
    raise exception 'A short reason is required when rejecting verification.'
      using errcode = 'MG400';
  end if;

  v_approved := v_decision = 'approve';

  select v.status into v_current_status
  from public.owner_verifications v
  where v.id = p_target_uid
  for update;
  if not found then
    raise exception 'Verification record not found.' using errcode = 'MG404';
  end if;
  if v_current_status <> 'pending' then
    raise exception 'Only pending verifications can be reviewed.'
      using errcode = 'MG412';
  end if;

  v_status := case when v_approved then 'approved' else 'rejected' end;

  update public.owner_verifications v
    set status = v_status,
        reviewer_uid = v_admin,
        review_notes = v_notes,
        reviewed_at = now(),
        updated_at = now()
  where v.id = p_target_uid;

  update public.public_profiles pp
    set is_owner_verified = v_approved,
        updated_at = now()
  where pp.id = p_target_uid;

  update public.properties p
    set owner_verified = v_approved,
        updated_at = now()
  where p.owner_id = p_target_uid;

  perform public.write_audit(
    v_admin,
    case when v_approved then 'verification.approve' else 'verification.reject' end,
    'owner_verification',
    p_target_uid::text,
    case
      when v_approved then format(
        'Approved owner verification for %s.', p_target_uid::text
      )
      else format(
        'Rejected owner verification for %s.', p_target_uid::text
      )
    end
  );

  perform public.notify_user(
    p_target_uid,
    case
      when v_approved then 'Owner verification approved'
      else 'Owner verification needs attention'
    end,
    case
      when v_approved then
        'Your owner verification is approved. Your listings now show the verified owner badge.'
      when v_notes is not null then
        'Your owner verification was rejected. Notes: ' || v_notes
      else
        'Your owner verification was rejected. You can resubmit updated documents.'
    end,
    'verification',
    jsonb_build_object('route', '/owner/verification')
  );

  return jsonb_build_object(
    'uid', p_target_uid::text,
    'status', v_status
  );
end;
$$;

-- ----------------------------------------------------------------------------
-- RPC: delete_my_account
-- ----------------------------------------------------------------------------

create or replace function public.delete_my_account()
returns jsonb
language plpgsql
security definer
set search_path = public, storage
as $$
declare
  v_uid uuid;
  v_jwt jsonb;
  v_auth_time bigint;
  v_property_id uuid;
begin
  v_uid := public.require_signed_in();

  v_jwt := auth.jwt();
  begin
    -- Firebase-style `auth_time` first, then Supabase's `amr[0].timestamp`
    -- authentication method time, then the access-token `iat` as a fallback.
    v_auth_time := coalesce(
      nullif(v_jwt ->> 'auth_time', '')::bigint,
      nullif(v_jwt -> 'amr' -> 0 ->> 'timestamp', '')::bigint,
      nullif(v_jwt ->> 'iat', '')::bigint
    );
  exception
    when others then v_auth_time := null;
  end;
  if v_auth_time is null
    or (extract(epoch from now()) - v_auth_time) > 600 then
    raise exception 'Please sign in again before deleting your account.'
      using errcode = 'MG410', hint = 'requires-recent-login';
  end if;

  perform public.enforce_rate_limit(v_uid, 'account_delete', 3600, 5);

  for v_property_id in
    select p.id from public.properties p where p.owner_id = v_uid
  loop
    begin
      delete from storage.objects o
      where o.bucket_id = 'property-images'
        and o.name like v_property_id::text || '/%';
    exception
      when others then null;
    end;
  end loop;

  begin
    delete from storage.objects o
    where o.bucket_id = 'profile-images'
      and o.name like v_uid::text || '/%';
  exception
    when others then null;
  end;

  begin
    delete from storage.objects o
    where o.bucket_id = 'verification-documents'
      and o.name like v_uid::text || '/%';
  exception
    when others then null;
  end;

  delete from public.properties p where p.owner_id = v_uid;
  delete from public.rate_limits r where r.uid = v_uid;
  delete from public.profiles p where p.id = v_uid;

  perform public.write_audit(
    v_uid,
    'account.delete',
    'user',
    v_uid::text,
    'Account deleted through the self-service deletion workflow.'
  );

  return jsonb_build_object('deleted', true);
end;
$$;

-- ----------------------------------------------------------------------------
-- RPC: broadcast_notification
-- ----------------------------------------------------------------------------

create or replace function public.broadcast_notification(
  p_title text,
  p_body text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_admin uuid;
  v_title text;
  v_body text;
  v_recipients integer := 0;
  v_delivered integer := 0;
  v_failed integer := 0;
begin
  v_admin := public.require_admin();
  perform public.enforce_rate_limit(v_admin, 'admin_broadcast', 3600, 30);

  v_title := btrim(coalesce(p_title, ''));
  if char_length(v_title) < 3 or char_length(v_title) > 100 then
    raise exception 'title is invalid.' using errcode = 'MG400';
  end if;

  v_body := btrim(coalesce(p_body, ''));
  if char_length(v_body) < 3 or char_length(v_body) > 500 then
    raise exception 'body is invalid.' using errcode = 'MG400';
  end if;

  insert into public.notifications
    (user_id, title, body, type, is_read, data, created_at)
  select
    p.id,
    v_title,
    v_body,
    'system',
    false,
    jsonb_build_object('type', 'system', 'route', '/notifications'),
    now()
  from (
    select p.id
    from public.profiles p
    where p.account_status = 'active'
    limit 5000
  ) p;
  get diagnostics v_recipients = row_count;

  -- No paid push provider on the free tier: in-app delivery is immediate.
  v_delivered := v_recipients;
  v_failed := 0;

  perform public.write_audit(
    v_admin,
    'notification.broadcast',
    'broadcast',
    'active_users',
    format(
      'Broadcast "%s" queued for %s users (%s push delivered, %s failed).',
      v_title, v_recipients, v_delivered, v_failed
    )
  );

  return jsonb_build_object(
    'recipients', v_recipients,
    'delivered', v_delivered,
    'failed', v_failed
  );
end;
$$;


-- ----------------------------------------------------------------------------
-- Row Level Security
-- ----------------------------------------------------------------------------

alter table public.profiles enable row level security;
alter table public.public_profiles enable row level security;
alter table public.properties enable row level security;
alter table public.favorites enable row level security;
alter table public.owner_verifications enable row level security;
alter table public.property_reports enable row level security;
alter table public.support_requests enable row level security;
alter table public.notifications enable row level security;
alter table public.devices enable row level security;
alter table public.admin_audit_logs enable row level security;
alter table public.admin_settings enable row level security;
alter table public.rate_limits enable row level security;
alter table public.booking_requests enable row level security;

-- profiles: self or admin read; self update only (guarded by trigger).
drop policy if exists mg_profiles_select on public.profiles;
create policy mg_profiles_select on public.profiles
  for select to authenticated
  using (id = auth.uid() or public.is_admin());

drop policy if exists mg_profiles_update_own on public.profiles;
create policy mg_profiles_update_own on public.profiles
  for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

-- public_profiles: public read; self update only; admin delete.
drop policy if exists mg_public_profiles_select on public.public_profiles;
create policy mg_public_profiles_select on public.public_profiles
  for select to anon, authenticated
  using (true);

drop policy if exists mg_public_profiles_update_own on public.public_profiles;
create policy mg_public_profiles_update_own on public.public_profiles
  for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

drop policy if exists mg_public_profiles_delete_admin on public.public_profiles;
create policy mg_public_profiles_delete_admin on public.public_profiles
  for delete to authenticated
  using (public.is_admin());

-- properties: approved public; owner reads own; admin reads all. Writes via RPC.
drop policy if exists mg_properties_select on public.properties;
create policy mg_properties_select on public.properties
  for select to anon, authenticated
  using (
    status = 'approved'
    or owner_id = auth.uid()
    or public.is_admin()
  );

-- favorites: strictly owner-scoped, active accounts only.
drop policy if exists mg_favorites_select on public.favorites;
create policy mg_favorites_select on public.favorites
  for select to authenticated
  using (user_id = auth.uid());

drop policy if exists mg_favorites_insert on public.favorites;
create policy mg_favorites_insert on public.favorites
  for insert to authenticated
  with check (user_id = auth.uid() and public.is_active_user());

drop policy if exists mg_favorites_update on public.favorites;
create policy mg_favorites_update on public.favorites
  for update to authenticated
  using (user_id = auth.uid() and public.is_active_user())
  with check (user_id = auth.uid() and public.is_active_user());

drop policy if exists mg_favorites_delete on public.favorites;
create policy mg_favorites_delete on public.favorites
  for delete to authenticated
  using (user_id = auth.uid() and public.is_active_user());

-- notifications: owner or admin read; owner updates read state only (trigger).
drop policy if exists mg_notifications_select on public.notifications;
create policy mg_notifications_select on public.notifications
  for select to authenticated
  using (user_id = auth.uid() or public.is_admin());

drop policy if exists mg_notifications_update on public.notifications;
create policy mg_notifications_update on public.notifications
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- owner_verifications: owner or admin read only.
drop policy if exists mg_owner_verifications_select on public.owner_verifications;
create policy mg_owner_verifications_select on public.owner_verifications
  for select to authenticated
  using (id = auth.uid() or public.is_admin());

-- devices: owner read/delete; active owner insert/update.
drop policy if exists mg_devices_select on public.devices;
create policy mg_devices_select on public.devices
  for select to authenticated
  using (user_id = auth.uid());

drop policy if exists mg_devices_insert on public.devices;
create policy mg_devices_insert on public.devices
  for insert to authenticated
  with check (user_id = auth.uid() and public.is_active_user());

drop policy if exists mg_devices_update on public.devices;
create policy mg_devices_update on public.devices
  for update to authenticated
  using (user_id = auth.uid() and public.is_active_user())
  with check (user_id = auth.uid() and public.is_active_user());

drop policy if exists mg_devices_delete on public.devices;
create policy mg_devices_delete on public.devices
  for delete to authenticated
  using (user_id = auth.uid());

-- property_reports: reporter or admin read; active users file own report;
-- admins update/delete.
drop policy if exists mg_property_reports_select on public.property_reports;
create policy mg_property_reports_select on public.property_reports
  for select to authenticated
  using (reporter_uid = auth.uid() or public.is_admin());

drop policy if exists mg_property_reports_insert on public.property_reports;
create policy mg_property_reports_insert on public.property_reports
  for insert to authenticated
  with check (
    reporter_uid = auth.uid()
    and public.is_active_user()
    and status = 'open'
    and char_length(reason) between 3 and 120
  );

drop policy if exists mg_property_reports_update_admin on public.property_reports;
create policy mg_property_reports_update_admin on public.property_reports
  for update to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists mg_property_reports_delete_admin on public.property_reports;
create policy mg_property_reports_delete_admin on public.property_reports
  for delete to authenticated
  using (public.is_admin());

-- support_requests: users can read/insert their own requests; admins can
-- read and manage every request.
drop policy if exists mg_support_requests_select on public.support_requests;
create policy mg_support_requests_select on public.support_requests
  for select to authenticated
  using (uid = auth.uid() or public.is_admin());

drop policy if exists mg_support_requests_insert on public.support_requests;
create policy mg_support_requests_insert on public.support_requests
  for insert to authenticated
  with check (
    uid = auth.uid()
    and public.is_active_user()
    and status = 'open'
    and char_length(subject) between 4 and 120
    and char_length(message) between 10 and 2000
  );

drop policy if exists mg_support_requests_update_admin on public.support_requests;
create policy mg_support_requests_update_admin on public.support_requests
  for update to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists mg_support_requests_delete_admin on public.support_requests;
create policy mg_support_requests_delete_admin on public.support_requests
  for delete to authenticated
  using (public.is_admin());

-- admin_audit_logs / admin_settings: admin read only, server writes.
drop policy if exists mg_admin_audit_logs_select on public.admin_audit_logs;
create policy mg_admin_audit_logs_select on public.admin_audit_logs
  for select to authenticated
  using (public.is_admin());

drop policy if exists mg_admin_settings_select on public.admin_settings;
create policy mg_admin_settings_select on public.admin_settings
  for select to authenticated
  using (public.is_admin());

-- rate_limits and booking_requests intentionally have no policies (deny all).

-- ----------------------------------------------------------------------------
-- Storage buckets and object policies
-- ----------------------------------------------------------------------------

insert into storage.buckets
  (id, name, public, file_size_limit, allowed_mime_types)
values
  ('profile-images', 'profile-images', true, 5242880,
   array['image/jpeg', 'image/png', 'image/webp']),
  ('property-images', 'property-images', true, 5242880,
   array['image/jpeg', 'image/png', 'image/webp']),
  ('verification-documents', 'verification-documents', false, 10485760,
   array['application/pdf', 'image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- profile-images: public read; owner writes/deletes uid/profile/**.
drop policy if exists mg_profile_images_select on storage.objects;
create policy mg_profile_images_select on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'profile-images');

drop policy if exists mg_profile_images_insert on storage.objects;
create policy mg_profile_images_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = auth.uid()::text
    and lower(coalesce(metadata ->> 'mimetype', ''))
      in ('image/jpeg', 'image/png', 'image/webp')
    and coalesce((metadata ->> 'size')::bigint, 0) <= 5242880
  );

drop policy if exists mg_profile_images_update on storage.objects;
create policy mg_profile_images_update on storage.objects
  for update to authenticated
  using (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = auth.uid()::text
    and lower(coalesce(metadata ->> 'mimetype', ''))
      in ('image/jpeg', 'image/png', 'image/webp')
    and coalesce((metadata ->> 'size')::bigint, 0) <= 5242880
  );

drop policy if exists mg_profile_images_delete on storage.objects;
create policy mg_profile_images_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- property-images: public read; active owner of the property writes/deletes
-- propertyId/images/**.
drop policy if exists mg_property_images_select on storage.objects;
create policy mg_property_images_select on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'property-images');

drop policy if exists mg_property_images_insert on storage.objects;
create policy mg_property_images_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'property-images'
    and public.is_active_user()
    and (storage.foldername(name))[2] = 'images'
    and public.owns_property((storage.foldername(name))[1])
    and lower(coalesce(metadata ->> 'mimetype', ''))
      in ('image/jpeg', 'image/png', 'image/webp')
    and coalesce((metadata ->> 'size')::bigint, 0) <= 5242880
  );

drop policy if exists mg_property_images_update on storage.objects;
create policy mg_property_images_update on storage.objects
  for update to authenticated
  using (
    bucket_id = 'property-images'
    and public.is_active_user()
    and (storage.foldername(name))[2] = 'images'
    and public.owns_property((storage.foldername(name))[1])
  )
  with check (
    bucket_id = 'property-images'
    and public.is_active_user()
    and (storage.foldername(name))[2] = 'images'
    and public.owns_property((storage.foldername(name))[1])
    and lower(coalesce(metadata ->> 'mimetype', ''))
      in ('image/jpeg', 'image/png', 'image/webp')
    and coalesce((metadata ->> 'size')::bigint, 0) <= 5242880
  );

drop policy if exists mg_property_images_delete on storage.objects;
create policy mg_property_images_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'property-images'
    and public.is_active_user()
    and (storage.foldername(name))[2] = 'images'
    and public.owns_property((storage.foldername(name))[1])
  );

-- verification-documents (private): owner or admin read; owner writes/deletes
-- uid/** with pdf/image types up to 10 MB.
drop policy if exists mg_verification_docs_select on storage.objects;
create policy mg_verification_docs_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'verification-documents'
    and (
      public.is_admin()
      or (storage.foldername(name))[1] = auth.uid()::text
    )
  );

drop policy if exists mg_verification_docs_insert on storage.objects;
create policy mg_verification_docs_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'verification-documents'
    and (storage.foldername(name))[1] = auth.uid()::text
    and lower(coalesce(metadata ->> 'mimetype', ''))
      in ('application/pdf', 'image/jpeg', 'image/png', 'image/webp')
    and coalesce((metadata ->> 'size')::bigint, 0) <= 10485760
  );

drop policy if exists mg_verification_docs_update on storage.objects;
create policy mg_verification_docs_update on storage.objects
  for update to authenticated
  using (
    bucket_id = 'verification-documents'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'verification-documents'
    and (storage.foldername(name))[1] = auth.uid()::text
    and lower(coalesce(metadata ->> 'mimetype', ''))
      in ('application/pdf', 'image/jpeg', 'image/png', 'image/webp')
    and coalesce((metadata ->> 'size')::bigint, 0) <= 10485760
  );

drop policy if exists mg_verification_docs_delete on storage.objects;
create policy mg_verification_docs_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'verification-documents'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- ----------------------------------------------------------------------------
-- Grants and function execution privileges
-- ----------------------------------------------------------------------------

grant usage on schema public to anon, authenticated, service_role;

revoke all on table
  public.profiles,
  public.public_profiles,
  public.properties,
  public.favorites,
  public.owner_verifications,
  public.property_reports,
  public.support_requests,
  public.notifications,
  public.devices,
  public.admin_audit_logs,
  public.admin_settings,
  public.rate_limits,
  public.booking_requests
from anon, authenticated;

grant select on public.public_profiles to anon;
grant select on public.properties to anon;

grant select on public.public_profiles to authenticated;
grant select on public.properties to authenticated;

grant select, update on public.profiles to authenticated;
grant update, delete on public.public_profiles to authenticated;
grant select, insert, update, delete on public.favorites to authenticated;
grant select, update on public.notifications to authenticated;
grant select, insert, update, delete on public.devices to authenticated;
grant select on public.owner_verifications to authenticated;
grant select, insert, update, delete on public.property_reports to authenticated;
grant select, insert, update, delete on public.support_requests to authenticated;
grant select on public.admin_audit_logs to authenticated;
grant select on public.admin_settings to authenticated;

grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;
grant all on all functions in schema public to service_role;

revoke execute on function
  public.set_updated_at(),
  public.protect_profile_fields(),
  public.protect_public_profile_fields(),
  public.protect_notification_fields(),
  public.mg_trimmed_text(jsonb),
  public.mg_require_text(jsonb, text, integer, integer),
  public.mg_optional_text(jsonb, text, integer),
  public.mg_require_one_of(jsonb, text, text[]),
  public.mg_require_int(jsonb, text, integer, integer),
  public.mg_optional_coordinate(jsonb, text, numeric, numeric),
  public.mg_require_string_list(jsonb, text, integer, integer, integer),
  public.mg_is_valid_property_image_url(text, text),
  public.mg_is_valid_document_path(text, text),
  public.enforce_rate_limit(uuid, text, integer, integer),
  public.write_audit(uuid, text, text, text, text),
  public.notify_user(uuid, text, text, text, jsonb),
  public.require_signed_in(),
  public.require_admin(),
  public.require_active_user(),
  public.require_owner(),
  public.is_active_owner()
from public, anon, authenticated;

revoke execute on function
  public.is_admin(),
  public.is_active_user(),
  public.owns_property(text)
from public;

grant execute on function
  public.is_admin(),
  public.is_active_user(),
  public.owns_property(text)
to anon, authenticated;

revoke execute on function
  public.create_my_profile(text, text, text, text, text),
  public.save_property(uuid, jsonb, boolean),
  public.delete_property(uuid),
  public.moderate_property(uuid, text, text),
  public.submit_owner_verification(text[]),
  public.review_owner_verification(uuid, text, text),
  public.delete_my_account(),
  public.broadcast_notification(text, text)
from public, anon;

grant execute on function
  public.create_my_profile(text, text, text, text, text),
  public.save_property(uuid, jsonb, boolean),
  public.delete_property(uuid),
  public.moderate_property(uuid, text, text),
  public.submit_owner_verification(text[]),
  public.review_owner_verification(uuid, text, text),
  public.delete_my_account(),
  public.broadcast_notification(text, text)
to authenticated;

-- Realtime streams need the tables in the supabase_realtime publication.
do $$
declare
  v_table text;
begin
  if exists (
    select 1 from pg_publication where pubname = 'supabase_realtime'
  ) then
    foreach v_table in array array[
      'profiles', 'public_profiles', 'properties', 'favorites',
      'notifications', 'owner_verifications', 'devices'
    ]
    loop
      if not exists (
        select 1
        from pg_publication_tables
        where pubname = 'supabase_realtime'
          and schemaname = 'public'
          and tablename = v_table
      ) then
        execute format(
          'alter publication supabase_realtime add table public.%I',
          v_table
        );
      end if;
    end loop;
  end if;
end;
$$;

