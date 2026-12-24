/// Supabase Storage bucket names and object paths.
///
/// Private verification documents live in a separate, non-public bucket so they
/// are never exposed through a public URL.
class StoragePaths {
  const StoragePaths._();

  static const String profileImagesBucket = 'profile-images';
  static const String propertyImagesBucket = 'property-images';
  static const String verificationDocumentsBucket = 'verification-documents';

  static String profileImage(String uid, String fileName) =>
      '$uid/profile/$fileName';

  static String propertyImage(String propertyId, String fileName) =>
      '$propertyId/images/$fileName';

  /// Owner verification records. Never exposed publicly; access is limited to
  /// the owning user and admins by Storage policies.
  static String verificationDocument(String uid, String fileName) =>
      '$uid/$fileName';

  static String propertyPrefix(String propertyId) => '$propertyId/';
  static String userPrefix(String uid) => '$uid/';
}
