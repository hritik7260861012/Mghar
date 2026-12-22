import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../core/config/app_config.dart';
import '../core/services/app_check_service.dart';
import '../core/services/firebase_bootstrap.dart';
import '../core/services/media_storage_service.dart';
import '../core/services/messaging_service.dart';
import '../core/services/preferences_service.dart';
import '../data/datasources/auth_data_source.dart';
import '../data/datasources/callable_data_source.dart';
import '../data/datasources/engagement_data_source.dart';
import '../data/datasources/property_data_source.dart';
import '../data/datasources/user_data_source.dart';
import '../data/datasources/verification_data_source.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/engagement_repositories.dart';
import '../data/repositories/property_repository.dart';
import '../data/repositories/user_repository.dart';
import '../data/repositories/verification_repository.dart';
import 'app_settings_controller.dart';
import 'auth_controller.dart';

/// Composition root. Widget tests construct this with fakes; production builds
/// it once in `main()` from real services.
class AppDependencies {
  AppDependencies({
    required this.preferences,
    required this.bootstrap,
    required this.authRepository,
    required this.userRepository,
    required this.propertyRepository,
    required this.verificationRepository,
    required this.notificationRepository,
    required this.supportRepository,
    required this.adminRepository,
    required this.mediaStorage,
    required this.messaging,
    this.appCheck = const AppCheckService(),
  }) {
    settings = AppSettingsController(preferences);
    auth = AuthController(authRepository);
  }

  factory AppDependencies.production({
    required PreferencesService preferences,
    required FirebaseBootstrapResult bootstrap,
  }) {
    if (bootstrap.isReady) {
      final firestore = FirebaseFirestore.instance;
      final authDataSource = FirebaseAuthDataSource(FirebaseAuth.instance);
      final userDataSource = FirebaseUserDataSource(firestore);
      final callables = FirebaseCallableDataSource(
        FirebaseFunctions.instanceFor(region: AppConfig.functionsRegion),
      );

      final userRepository = FirebaseUserRepository(userDataSource);
      return AppDependencies(
        preferences: preferences,
        bootstrap: bootstrap,
        authRepository: FirebaseAuthRepository(
          authDataSource,
          userDataSource,
          callables,
        ),
        userRepository: userRepository,
        propertyRepository: FirebasePropertyRepository(
          FirebasePropertyDataSource(firestore),
          callables,
        ),
        verificationRepository: FirebaseVerificationRepository(
          FirebaseVerificationDataSource(firestore),
          callables,
        ),
        notificationRepository: FirebaseNotificationRepository(
          FirebaseNotificationDataSource(firestore),
        ),
        supportRepository: FirebaseSupportRepository(
          FirebaseSupportDataSource(firestore),
        ),
        adminRepository: FirebaseAdminRepository(
          FirebaseAdminDataSource(firestore),
          userRepository,
          callables,
        ),
        mediaStorage: FirebaseMediaStorageService(FirebaseStorage.instance),
        messaging: FirebaseMessagingService(FirebaseMessaging.instance),
      );
    }

    return AppDependencies(
      preferences: preferences,
      bootstrap: bootstrap,
      authRepository: const UnavailableAuthRepository(),
      userRepository: const UnavailableUserRepository(),
      propertyRepository: const UnavailablePropertyRepository(),
      verificationRepository: const UnavailableVerificationRepository(),
      notificationRepository: const UnavailableNotificationRepository(),
      supportRepository: const UnavailableSupportRepository(),
      adminRepository: const UnavailableAdminRepository(),
      mediaStorage: const UnavailableMediaStorageService(),
      messaging: const UnavailableMessagingService(),
    );
  }

  final PreferencesService preferences;
  final FirebaseBootstrapResult bootstrap;
  final AuthRepository authRepository;
  final UserRepository userRepository;
  final PropertyRepository propertyRepository;
  final VerificationRepository verificationRepository;
  final NotificationRepository notificationRepository;
  final SupportRepository supportRepository;
  final AdminRepository adminRepository;
  final MediaStorageService mediaStorage;
  final MessagingService messaging;
  final AppCheckService appCheck;

  late final AppSettingsController settings;
  late final AuthController auth;

  void dispose() {
    auth.dispose();
    settings.dispose();
  }
}
