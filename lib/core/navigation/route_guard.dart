import '../../data/models/user_role.dart';
import 'app_routes.dart';

enum AuthGateStatus { initializing, signedOut, signedIn }

/// Pure, testable route protection. The UI never decides authorization alone:
/// Supabase RLS/storage policies enforce the same boundaries server-side.
class RouteGuard {
  const RouteGuard._();

  /// Returns the location to redirect to, or null to allow navigation.
  static String? redirect({
    required String location,
    required AuthGateStatus status,
    UserRole? role,
  }) {
    final path = location.split('?').first;

    if (status == AuthGateStatus.initializing) {
      // Keep the recovery route alive while SupabaseAuth exchanges the reset
      // link for a session, otherwise the deep link would be lost.
      return path == AppRoutes.splash || path == AppRoutes.resetPassword
          ? null
          : AppRoutes.splash;
    }

    if (status == AuthGateStatus.signedOut) {
      if (path == AppRoutes.splash) return null;
      if (AppRoutes.isProtected(path)) {
        return AppRoutes.loginWithRedirect(path);
      }
      return null;
    }

    // Signed in.
    final home = AppRoutes.homeForRole(role ?? UserRole.renter);

    if (path == AppRoutes.splash) return home;
    if (path == AppRoutes.login ||
        path == AppRoutes.register ||
        path == AppRoutes.forgotPassword) {
      return home;
    }

    if (AppRoutes.requiresAdmin(path)) {
      return role == UserRole.admin ? null : AppRoutes.unauthorized;
    }
    if (AppRoutes.requiresOwner(path)) {
      return role == UserRole.owner ? null : AppRoutes.unauthorized;
    }
    if (AppRoutes.requiresRenter(path)) {
      return role == UserRole.renter ? null : AppRoutes.unauthorized;
    }

    return null;
  }

  /// Whether a signed-in role may open an arbitrary location. Used after login
  /// when respecting a `from` parameter.
  static bool canAccess({required String location, required UserRole role}) {
    final path = location.split('?').first;
    if (AppRoutes.requiresAdmin(path)) return role == UserRole.admin;
    if (AppRoutes.requiresOwner(path)) return role == UserRole.owner;
    if (AppRoutes.requiresRenter(path)) return role == UserRole.renter;
    return true;
  }
}
