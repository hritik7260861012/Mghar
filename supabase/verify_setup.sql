-- ============================================================================
-- MGARH Supabase setup verification (READ-ONLY, safe on production)
-- ============================================================================
-- Paste into the Supabase SQL Editor after applying
-- `supabase/migrations/0001_init.sql`. This script only reads catalog views
-- and metadata; it never creates, updates or deletes application data.
-- ============================================================================

-- 1. Required tables ----------------------------------------------------------
with expected(name) as (
  values
    ('profiles'),
    ('public_profiles'),
    ('properties'),
    ('favorites'),
    ('owner_verifications'),
    ('property_reports'),
    ('support_requests'),
    ('notifications'),
    ('devices'),
    ('admin_audit_logs'),
    ('admin_settings'),
    ('rate_limits'),
    ('booking_requests')
)
select
  e.name as table_name,
  (to_regclass('public.' || e.name) is not null) as exists
from expected e
order by e.name;

-- 2. Row Level Security enabled ----------------------------------------------
with expected(name) as (
  values
    ('profiles'), ('public_profiles'), ('properties'), ('favorites'),
    ('owner_verifications'), ('property_reports'), ('support_requests'),
    ('notifications'), ('devices'), ('admin_audit_logs'), ('admin_settings'),
    ('rate_limits'), ('booking_requests')
)
select
  e.name as table_name,
  coalesce(c.relrowsecurity, false) as rls_enabled
from expected e
left join pg_class c on c.oid = to_regclass('public.' || e.name)
order by e.name;

-- 3. Required RLS policies ---------------------------------------------------
select tablename, count(*) as policy_count
from pg_policies
where schemaname = 'public'
  and tablename in (
    'profiles', 'public_profiles', 'properties', 'favorites',
    'owner_verifications', 'property_reports', 'support_requests',
    'notifications', 'devices', 'admin_audit_logs', 'admin_settings'
  )
group by tablename
order by tablename;

-- 4. Required SECURITY DEFINER RPCs -----------------------------------------
with expected(name) as (
  values
    ('create_my_profile'),
    ('save_property'),
    ('delete_property'),
    ('moderate_property'),
    ('submit_owner_verification'),
    ('review_owner_verification'),
    ('delete_my_account'),
    ('broadcast_notification')
)
select
  e.name as rpc_name,
  (p.oid is not null) as exists,
  coalesce(p.prosecdef, false) as security_definer
from expected e
left join pg_proc p
  on p.proname = e.name
 and p.pronamespace = 'public'::regnamespace
order by e.name;

-- 5. Storage buckets and policies -------------------------------------------
select id, public, file_size_limit, allowed_mime_types
from storage.buckets
where id in ('profile-images', 'property-images', 'verification-documents')
order by id;

select policyname, cmd
from pg_policies
where schemaname = 'storage'
  and tablename = 'objects'
  and policyname like 'mg_%'
order by policyname;

-- 6. Realtime publication ----------------------------------------------------
with expected(name) as (
  values
    ('profiles'), ('public_profiles'), ('properties'), ('favorites'),
    ('notifications'), ('owner_verifications'), ('devices')
)
select
  e.name as table_name,
  (p.tablename is not null) as in_supabase_realtime
from expected e
left join pg_publication_tables p
  on p.schemaname = 'public'
 and p.tablename = e.name
 and p.pubname = 'supabase_realtime'
order by e.name;
