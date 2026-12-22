import 'app_user.dart';
import 'user_role.dart';

/// The trusted representation of a signed-in account.
///
/// [effectiveRole] is derived from the Firebase custom claim, not only from the
/// Firestore document, so editing the profile document cannot grant admin
/// access. A document claiming `admin` without the claim is downgraded to
/// renter and the admin panel remains inaccessible.
class AuthSession {
  const AuthSession({required this.user, required this.hasAdminClaim});

  final AppUser user;
  final bool hasAdminClaim;

  UserRole get effectiveRole {
    if (hasAdminClaim) return UserRole.admin;
    return user.role.isPublicRole ? user.role : UserRole.renter;
  }

  bool get isAdmin => effectiveRole == UserRole.admin;
  bool get isOwner => effectiveRole == UserRole.owner;
  bool get isRenter => effectiveRole == UserRole.renter;

  /// Only active accounts keep a session; suspended/deactivated accounts are
  /// signed out by the auth controller.
  bool get canAccessApp => user.accountStatus.allowsAccess;

  AuthSession copyWithUser(AppUser updated) =>
      AuthSession(user: updated, hasAdminClaim: hasAdminClaim);
}
