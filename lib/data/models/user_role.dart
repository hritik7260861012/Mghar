import '../../core/localization/app_localizations.dart';

/// Canonical MGARH roles. Renter terminology is used everywhere; the word
/// "tenant" is intentionally absent from the product.
enum UserRole {
  renter('renter'),
  owner('owner'),
  admin('admin');

  const UserRole(this.value);

  final String value;

  /// Roles the public registration form may offer.
  static const List<UserRole> publicRegistrationRoles = <UserRole>[
    UserRole.renter,
    UserRole.owner,
  ];

  static UserRole? tryParse(Object? raw) {
    if (raw is UserRole) return raw;
    if (raw is! String) return null;
    for (final role in UserRole.values) {
      if (role.value == raw.trim().toLowerCase()) return role;
    }
    return null;
  }

  static UserRole parseOrDefault(
    Object? raw, {
    UserRole fallback = UserRole.renter,
  }) => tryParse(raw) ?? fallback;

  bool get isRenter => this == UserRole.renter;
  bool get isOwner => this == UserRole.owner;
  bool get isAdmin => this == UserRole.admin;
  bool get isPublicRole => this == UserRole.renter || this == UserRole.owner;
}

extension UserRoleL10n on UserRole {
  String label(AppLocalizations l10n) => switch (this) {
    UserRole.renter => l10n.roleRenter,
    UserRole.owner => l10n.roleOwner,
    UserRole.admin => l10n.navAdmin,
  };
}

enum AccountStatus {
  active('active'),
  pendingVerification('pendingVerification'),
  suspended('suspended'),
  deactivated('deactivated');

  const AccountStatus(this.value);

  final String value;

  static AccountStatus parse(Object? raw) {
    if (raw is AccountStatus) return raw;
    if (raw is String) {
      for (final status in AccountStatus.values) {
        if (status.value == raw) return status;
      }
    }
    return AccountStatus.active;
  }

  bool get allowsAccess => this == AccountStatus.active;
}
