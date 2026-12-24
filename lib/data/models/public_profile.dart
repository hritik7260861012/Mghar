import 'model_utils.dart';
import 'user_role.dart';

/// Publicly readable profile stored in `public.public_profiles`.
///
/// Only fields intentionally approved for display live here. Email, phone and
/// other private identifiers must never be written to this row.
class PublicProfile {
  const PublicProfile({
    required this.uid,
    required this.displayName,
    required this.role,
    this.city,
    this.profileImageUrl,
    this.isOwnerVerified = false,
    this.updatedAt,
  });

  final String uid;
  final String displayName;
  final UserRole role;
  final String? city;
  final String? profileImageUrl;
  final bool isOwnerVerified;
  final DateTime? updatedAt;

  factory PublicProfile.fromMap(String uid, Map<String, dynamic> map) {
    return PublicProfile(
      uid: uid,
      displayName: parseNullableString(map['displayName']) ?? '',
      role: UserRole.parseOrDefault(map['role']),
      city: parseNullableString(map['city']),
      profileImageUrl: parseNullableString(map['profileImageUrl']),
      isOwnerVerified: parseBool(map['isOwnerVerified']),
      updatedAt: parseFirestoreDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'displayName': displayName.trim(),
      'role': role.value,
      'city': city,
      'profileImageUrl': profileImageUrl,
      'isOwnerVerified': isOwnerVerified,
    };
  }
}
