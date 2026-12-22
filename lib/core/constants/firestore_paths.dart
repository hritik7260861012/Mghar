/// Single source of truth for every Firestore path used by the client.
///
/// Keeping paths centralized avoids typo-driven data leaks and makes the
/// security-rules review straightforward. See `docs/DATABASE_SCHEMA.md`.
class FirestorePaths {
  const FirestorePaths._();

  static const String users = 'users';
  static const String publicProfiles = 'public_profiles';
  static const String properties = 'properties';
  static const String bookingRequests = 'booking_requests';
  static const String ownerVerifications = 'owner_verifications';
  static const String propertyReports = 'property_reports';
  static const String notifications = 'notifications';
  static const String supportRequests = 'support_requests';
  static const String adminSettings = 'admin_settings';
  static const String adminAuditLogs = 'admin_audit_logs';

  static String user(String uid) => '$users/$uid';
  static String publicProfile(String uid) => '$publicProfiles/$uid';
  static String userFavorites(String uid) => '${user(uid)}/favorites';
  static String userFavorite(String uid, String propertyId) =>
      '${userFavorites(uid)}/$propertyId';
  static String userNotifications(String uid) => '${user(uid)}/notifications';
  static String userDevices(String uid) => '${user(uid)}/devices';
  static String userDevice(String uid, String tokenId) =>
      '${userDevices(uid)}/$tokenId';

  // Reserved for Phase 2/3 foundations.
  static String property(String propertyId) => '$properties/$propertyId';
  static String bookingRequest(String id) => '$bookingRequests/$id';
  static String ownerVerification(String uid) => '$ownerVerifications/$uid';
  static String propertyReport(String id) => '$propertyReports/$id';
  static String supportRequest(String id) => '$supportRequests/$id';
}
