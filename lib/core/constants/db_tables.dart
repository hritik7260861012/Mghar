/// Single source of truth for every Postgres table used by the client.
///
/// Keeping table names centralized avoids typo-driven data leaks and makes the
/// RLS and RPC review straightforward. See `docs/DATABASE_SCHEMA.md`.
class DbTables {
  const DbTables._();

  static const String profiles = 'profiles';
  static const String publicProfiles = 'public_profiles';
  static const String properties = 'properties';
  static const String favorites = 'favorites';
  static const String bookingRequests = 'booking_requests';
  static const String ownerVerifications = 'owner_verifications';
  static const String propertyReports = 'property_reports';
  static const String notifications = 'notifications';
  static const String supportRequests = 'support_requests';
  static const String devices = 'devices';
  static const String adminSettings = 'admin_settings';
  static const String adminAuditLogs = 'admin_audit_logs';
  static const String rateLimits = 'rate_limits';
}
