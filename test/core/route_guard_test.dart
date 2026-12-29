import 'package:flutter_test/flutter_test.dart';
import 'package:mgarh/core/navigation/app_routes.dart';
import 'package:mgarh/core/navigation/route_guard.dart';
import 'package:mgarh/data/models/user_role.dart';

void main() {
  group('RouteGuard.redirect while initializing', () {
    test('keeps splash', () {
      expect(
        RouteGuard.redirect(
          location: AppRoutes.splash,
          status: AuthGateStatus.initializing,
        ),
        isNull,
      );
    });

    test('sends every other route to splash', () {
      expect(
        RouteGuard.redirect(
          location: AppRoutes.home,
          status: AuthGateStatus.initializing,
        ),
        AppRoutes.splash,
      );
    });

    test('keeps the password recovery route alive during initialization', () {
      expect(
        RouteGuard.redirect(
          location: AppRoutes.resetPassword,
          status: AuthGateStatus.initializing,
        ),
        isNull,
      );
    });
  });

  group('RouteGuard.redirect while signed out', () {
    test('public routes are allowed', () {
      for (final route in <String>[
        AppRoutes.home,
        AppRoutes.search,
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.help,
        AppRoutes.privacy,
        AppRoutes.terms,
      ]) {
        expect(
          RouteGuard.redirect(
            location: route,
            status: AuthGateStatus.signedOut,
          ),
          isNull,
          reason: '$route should be public',
        );
      }
    });

    test('protected routes redirect to login with a from parameter', () {
      final target = RouteGuard.redirect(
        location: AppRoutes.renterDashboard,
        status: AuthGateStatus.signedOut,
      );
      expect(target, AppRoutes.loginWithRedirect(AppRoutes.renterDashboard));
      expect(target, contains('from=%2Frenter'));
    });
  });

  group('RouteGuard.redirect while signed in', () {
    test('splash goes to the role home', () {
      expect(
        RouteGuard.redirect(
          location: AppRoutes.splash,
          status: AuthGateStatus.signedIn,
          role: UserRole.owner,
        ),
        AppRoutes.ownerDashboard,
      );
    });

    test('auth screens redirect to the role home', () {
      expect(
        RouteGuard.redirect(
          location: AppRoutes.login,
          status: AuthGateStatus.signedIn,
          role: UserRole.renter,
        ),
        AppRoutes.renterDashboard,
      );
    });

    test('role areas reject the wrong role', () {
      expect(
        RouteGuard.redirect(
          location: AppRoutes.adminDashboard,
          status: AuthGateStatus.signedIn,
          role: UserRole.owner,
        ),
        AppRoutes.unauthorized,
      );
      expect(
        RouteGuard.redirect(
          location: AppRoutes.ownerProperties,
          status: AuthGateStatus.signedIn,
          role: UserRole.renter,
        ),
        AppRoutes.unauthorized,
      );
      expect(
        RouteGuard.redirect(
          location: AppRoutes.adminDashboard,
          status: AuthGateStatus.signedIn,
          role: UserRole.admin,
        ),
        isNull,
      );
    });
  });

  test('canAccess mirrors route requirements', () {
    expect(
      RouteGuard.canAccess(
        location: AppRoutes.adminUsers,
        role: UserRole.admin,
      ),
      isTrue,
    );
    expect(
      RouteGuard.canAccess(
        location: AppRoutes.adminUsers,
        role: UserRole.owner,
      ),
      isFalse,
    );
    expect(
      RouteGuard.canAccess(
        location: AppRoutes.ownerBookings,
        role: UserRole.owner,
      ),
      isTrue,
    );
    expect(
      RouteGuard.canAccess(location: AppRoutes.home, role: UserRole.renter),
      isTrue,
    );
  });
}
