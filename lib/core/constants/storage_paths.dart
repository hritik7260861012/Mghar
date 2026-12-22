/// Firebase Storage paths. Private verification documents intentionally live
/// outside the publicly readable `users/` and `properties/` directories.
class StoragePaths {
  const StoragePaths._();

  static String profileImage(String uid, String fileName) =>
      'users/$uid/profile/$fileName';

  static String propertyImage(String propertyId, String fileName) =>
      'properties/$propertyId/images/$fileName';

  static String propertyVideo(String propertyId, String fileName) =>
      'properties/$propertyId/videos/$fileName';

  /// Owner verification records. Never exposed publicly; access is limited to
  /// the owning user and trusted admins by `storage.rules`.
  static String verificationDocument(String uid, String fileName) =>
      'verification_documents/$uid/$fileName';
}
