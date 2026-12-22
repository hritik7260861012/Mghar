/// Static, user-agnostic constants shared across MGARH.
class AppConstants {
  const AppConstants._();

  /// Current onboarding content version. Bump to re-show onboarding after a
  /// major product change.
  static const int onboardingVersion = 1;

  static const String defaultCountry = 'India';
  static const String defaultCountryCode = '+91';

  /// Self-service registration never allows this role. Admin is granted only
  /// through trusted server-side custom claims.
  static const String adminRole = 'admin';

  static const int otpLength = 6;
  static const Duration otpResendCooldown = Duration(seconds: 30);
  static const Duration phoneVerificationTimeout = Duration(seconds: 60);

  static const int pageSize = 12;
  static const int homePreviewSize = 6;

  static const List<String> popularCities = <String>[
    'Jaipur',
    'Delhi',
    'Mumbai',
    'Bengaluru',
    'Hyderabad',
    'Pune',
    'Ahmedabad',
    'Lucknow',
    'Indore',
    'Chandigarh',
    'Kota',
    'Surat',
  ];
}
