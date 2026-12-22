/// Central, compile-time configuration for MGARH.
///
/// Values that vary per environment are supplied with `--dart-define` so that
/// no secret ever lives in source control. See `.env.example` and
/// `docs/FIREBASE_SETUP.md` for the complete list.
class AppConfig {
  const AppConfig._();

  static const String appName = 'MGARH';
  static const String legalEntityName = 'MGARH';
  static const String currencySymbol = '\u20B9';
  static const String supportEmail = String.fromEnvironment(
    'MGARH_SUPPORT_EMAIL',
    defaultValue: 'support@mgarh.in',
  );
  static const String privacyPolicyUrl = String.fromEnvironment(
    'MGARH_PRIVACY_POLICY_URL',
    defaultValue: '',
  );

  /// App Check reCAPTCHA v3 site key for the web client. (Phone Auth on the
  /// web uses the reCAPTCHA configuration managed by Firebase Auth itself.)
  static const String appCheckWebSiteKey = String.fromEnvironment(
    'MGARH_APPCHECK_WEB_SITE_KEY',
    defaultValue: '',
  );

  /// Web push VAPID key from Firebase Console > Cloud Messaging.
  static const String fcmWebVapidKey = String.fromEnvironment(
    'MGARH_FCM_WEB_VAPID_KEY',
    defaultValue: '',
  );

  /// Enables the Firebase Emulator Suite during local development only.
  static const bool useFirebaseEmulator = bool.fromEnvironment(
    'MGARH_USE_FIREBASE_EMULATOR',
    defaultValue: false,
  );
  static const String emulatorHost = String.fromEnvironment(
    'MGARH_EMULATOR_HOST',
    defaultValue: '127.0.0.1',
  );
  static const int firestoreEmulatorPort = int.fromEnvironment(
    'MGARH_FIRESTORE_EMULATOR_PORT',
    defaultValue: 8080,
  );
  static const int authEmulatorPort = int.fromEnvironment(
    'MGARH_AUTH_EMULATOR_PORT',
    defaultValue: 9099,
  );
  static const int storageEmulatorPort = int.fromEnvironment(
    'MGARH_STORAGE_EMULATOR_PORT',
    defaultValue: 9199,
  );
  static const int functionsEmulatorPort = int.fromEnvironment(
    'MGARH_FUNCTIONS_EMULATOR_PORT',
    defaultValue: 5001,
  );

  /// Cloud Functions region used by every trusted Phase 2 callable. Must match
  /// the `region` passed to `onCall` in `functions/src`.
  static const String functionsRegion = String.fromEnvironment(
    'MGARH_FUNCTIONS_REGION',
    defaultValue: 'asia-south1',
  );

  /// Maximum accepted profile image size (5 MB).
  static const int maxImageBytes = 5 * 1024 * 1024;

  /// Maximum accepted verification document size (10 MB).
  static const int maxVerificationDocBytes = 10 * 1024 * 1024;
}
