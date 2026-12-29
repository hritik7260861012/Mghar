import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../core/navigation/app_routes.dart';
import '../core/navigation/route_guard.dart';
import '../data/models/auth_models.dart';
import '../data/models/property.dart';
import '../features/admin/admin_screens.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/link_phone_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/otp_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/reset_password_screen.dart';
import '../features/dashboard/favorites_bookings_screens.dart';
import '../features/dashboard/owner_dashboard_screens.dart';
import '../features/dashboard/renter_dashboard_screen.dart';
import '../features/help/help_screen.dart';
import '../features/home/home_screen.dart';
import '../features/legal/legal_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/owner/owner_property_form_screen.dart';
import '../features/owner/owner_verification_screen.dart';
import '../features/profile/profile_edit_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/property/property_details_screen.dart';
import '../features/search/search_screen.dart';
import '../features/settings/settings_screens.dart';
import '../features/startup/error_screens.dart';
import '../features/startup/splash_screen.dart';
import 'app_dependencies.dart';

GoRouter createRouter(AppDependencies dependencies) {
  final auth = dependencies.auth;
  final settings = dependencies.settings;

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: Listenable.merge(<Listenable>[auth, settings]),
    redirect: (context, state) {
      final location = state.uri.toString();
      final path = state.uri.path;

      if (!settings.isRestored) return AppRoutes.splash;

      if (path == AppRoutes.splash && auth.status == AuthGateStatus.signedOut) {
        return settings.onboardingCompleted
            ? AppRoutes.home
            : AppRoutes.onboarding;
      }

      if (path == AppRoutes.home &&
          !settings.onboardingCompleted &&
          auth.status == AuthGateStatus.signedOut) {
        return AppRoutes.onboarding;
      }

      return RouteGuard.redirect(
        location: location,
        status: auth.status,
        role: auth.role,
      );
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => SearchScreen(
          initialCriteria: PropertySearchCriteria.fromQueryParameters(
            state.uri.queryParameters,
          ),
        ),
      ),
      GoRoute(
        path: '/property/:propertyId',
        builder: (context, state) => PropertyDetailsScreen(
          propertyId: state.pathParameters['propertyId'] ?? '',
          initialProperty: state.extra is Property
              ? state.extra! as Property
              : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) =>
            LoginScreen(redirectTo: state.uri.queryParameters['from']),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (context, state) => OtpScreen(
          challenge: state.extra is PhoneAuthChallenge
              ? state.extra! as PhoneAuthChallenge
              : null,
        ),
      ),
      GoRoute(
        path: '/link-phone',
        builder: (context, state) => const LinkPhoneScreen(),
      ),
      GoRoute(
        path: AppRoutes.renterDashboard,
        builder: (context, state) => const RenterDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.renterFavorites,
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: AppRoutes.renterBookings,
        builder: (context, state) => const BookingsScreen(isOwner: false),
      ),
      GoRoute(
        path: AppRoutes.ownerDashboard,
        builder: (context, state) => const OwnerDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.ownerProperties,
        builder: (context, state) => const OwnerPropertiesScreen(),
      ),
      GoRoute(
        path: AppRoutes.ownerAddProperty,
        builder: (context, state) => const OwnerPropertyFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.ownerEditPropertyPattern,
        builder: (context, state) => OwnerPropertyFormScreen(
          propertyId: state.pathParameters['propertyId'] ?? '',
          initialProperty: state.extra is Property
              ? state.extra! as Property
              : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.ownerBookings,
        builder: (context, state) => const BookingsScreen(isOwner: true),
      ),
      GoRoute(
        path: AppRoutes.ownerVerification,
        builder: (context, state) => const OwnerVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminUsers,
        builder: (context, state) => const AdminUsersScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminProperties,
        builder: (context, state) => const AdminPropertiesScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminVerifications,
        builder: (context, state) => const AdminVerificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminReports,
        builder: (context, state) => const AdminReportsScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminNotifications,
        builder: (context, state) => const AdminBroadcastScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminAuditLogs,
        builder: (context, state) => const AdminAuditLogsScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminSettings,
        builder: (context, state) =>
            const AdminPlaceholderScreen(isNotifications: false),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.profileEdit,
        builder: (context, state) => const ProfileEditScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const LanguageScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.help,
        builder: (context, state) => const HelpScreen(),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (context, state) => const LegalScreen(isPrivacy: true),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => const LegalScreen(isPrivacy: false),
      ),
      GoRoute(
        path: AppRoutes.unauthorized,
        builder: (context, state) => const UnauthorizedScreen(),
      ),
      GoRoute(
        path: AppRoutes.notFound,
        builder: (context, state) => const NotFoundScreen(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
}
