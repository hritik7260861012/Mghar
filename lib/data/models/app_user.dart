import '../../core/localization/app_localizations.dart';
import 'model_utils.dart';
import 'user_role.dart';

/// Private account row stored in `public.profiles`.
///
/// The role stored here is protected by RLS and triggers: a user can never
/// change it. Administrator privileges are resolved from this server-managed
/// role in `AuthSession`, so a tampered client payload alone grants nothing.
class AppUser {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    this.phone,
    required this.role,
    this.preferredLanguage = AppLanguage.english,
    this.profileImageUrl,
    this.accountStatus = AccountStatus.active,
    this.emailVerified = false,
    this.phoneVerified = false,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String? phone;
  final UserRole role;
  final AppLanguage preferredLanguage;
  final String? profileImageUrl;
  final AccountStatus accountStatus;
  final bool emailVerified;
  final bool phoneVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPublicRole => role.isPublicRole;

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      fullName: parseNullableString(map['fullName']) ?? '',
      email: parseNullableString(map['email']) ?? '',
      phone: parseNullableString(map['phone']),
      role: UserRole.parseOrDefault(map['role']),
      preferredLanguage: parseLanguage(map['preferredLanguage']),
      profileImageUrl: parseNullableString(map['profileImageUrl']),
      accountStatus: AccountStatus.parse(map['accountStatus']),
      emailVerified: parseBool(map['emailVerified']),
      phoneVerified: parseBool(map['phoneVerified']),
      createdAt: parseFirestoreDate(map['createdAt']),
      updatedAt: parseFirestoreDate(map['updatedAt']),
    );
  }

  /// Document body for a brand-new account. Timestamps are added by the
  /// repository with `FieldValue.serverTimestamp()` so the client cannot forge
  /// them.
  Map<String, dynamic> toCreateMap() {
    return <String, dynamic>{
      'uid': uid,
      'fullName': fullName.trim(),
      'email': email.trim().toLowerCase(),
      if (phone != null && phone!.trim().isNotEmpty) 'phone': phone!.trim(),
      'role': role.value,
      'preferredLanguage': preferredLanguage.code,
      'profileImageUrl': profileImageUrl,
      'accountStatus': accountStatus.value,
      'emailVerified': emailVerified,
      'phoneVerified': phoneVerified,
    };
  }

  /// Fields a user may update about themselves. Role, email, account status
  /// and verification flags are deliberately excluded.
  Map<String, dynamic> toSelfEditableMap() {
    return <String, dynamic>{
      'fullName': fullName.trim(),
      'preferredLanguage': preferredLanguage.code,
      'profileImageUrl': profileImageUrl,
      'phone': phone,
    };
  }

  AppUser copyWith({
    String? fullName,
    String? phone,
    AppLanguage? preferredLanguage,
    String? profileImageUrl,
    bool clearProfileImage = false,
    AccountStatus? accountStatus,
    bool? emailVerified,
    bool? phoneVerified,
    DateTime? updatedAt,
  }) {
    return AppUser(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      role: role,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      profileImageUrl: clearProfileImage
          ? null
          : (profileImageUrl ?? this.profileImageUrl),
      accountStatus: accountStatus ?? this.accountStatus,
      emailVerified: emailVerified ?? this.emailVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'AppUser(uid: $uid, role: ${role.value}, status: ${accountStatus.value})';
}
