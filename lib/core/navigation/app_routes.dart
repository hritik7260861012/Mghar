import '../../data/models/user_role.dart';

/// Every navigable MGARH route in one place. Guards and tests reference these
/// constants instead of raw strings.
class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String home = '/';
  static const String search = '/search';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String otp = '/otp';

  static const String renterDashboard = '/renter';
  static const String renterFavorites = '/renter/favorites';
  static const String renterBookings = '/renter/bookings';

  static const String ownerDashboard = '/owner';
  static const String ownerProperties = '/owner/properties';
  static const String ownerAddProperty = '/owner/properties/add';
  static const String ownerEditPropertyPattern =
      '/owner/properties/:propertyId/edit';
  static String ownerEditProperty(String propertyId) =>
      '/owner/properties/$propertyId/edit';
  static const String ownerBookings = '/owner/bookings';
  static const String ownerVerification = '/owner/verification';

  static const String adminDashboard = '/admin';
  static const String adminUsers = '/admin/users';
  static const String adminProperties = '/admin/properties';
  static const String adminVerifications = '/admin/verifications';
  static const String adminReports = '/admin/reports';
  static const String adminNotifications = '/admin/notifications';
  static const String adminAuditLogs = '/admin/audit-logs';
  static const String adminSettings = '/admin/settings';

  static const String profile = '/profile';
  static const String profileEdit = '/profile/edit';
  static const String settings = '/settings';
  static const String language = '/language';
  static const String notifications = '/notifications';
  static const String help = '/help';
  static const String privacy = '/legal/privacy';
  static const String terms = '/legal/terms';
  static const String unauthorized = '/unauthorized';
  static const String notFound = '/not-found';

  static const Set<String> publicRoutes = <String>{
    splash,
    onboarding,
    home,
    search,
    login,
    register,
    forgotPassword,
    resetPassword,
    otp,
    help,
    privacy,
    terms,
    unauthorized,
    notFound,
  };

  static const List<String> protectedPrefixes = <String>[
    '/renter',
    '/owner',
    '/admin',
    '/settings',
    '/profile',
    '/notifications',
  ];

  static bool isProtected(String location) =>
      protectedPrefixes.any((prefix) => location.startsWith(prefix));

  static bool requiresAdmin(String location) => location.startsWith('/admin');
  static bool requiresOwner(String location) => location.startsWith('/owner');
  static bool requiresRenter(String location) => location.startsWith('/renter');

  static String homeForRole(UserRole role) => switch (role) {
    UserRole.admin => adminDashboard,
    UserRole.owner => ownerDashboard,
    UserRole.renter => renterDashboard,
  };

  static String loginWithRedirect(String from) =>
      '$login?from=${Uri.encodeQueryComponent(from)}';

  /// Paths that are meaningful as the app's browser title.
  static String titleKeyFor(String location) {
    final path = location.split('?').first;
    if (path == home) return 'home';
    if (path == login) return 'login';
    if (path == register) return 'register';
    if (path.startsWith(adminDashboard)) return 'admin';
    if (path.startsWith(ownerDashboard)) return 'owner';
    if (path.startsWith(renterDashboard)) return 'renter';
    if (path == settings || path.startsWith('$settings/')) return 'settings';
    if (path == help) return 'help';
    if (path == privacy) return 'privacy';
    if (path == terms) return 'terms';
    if (path == onboarding) return 'onboarding';
    return 'home';
  }
}
