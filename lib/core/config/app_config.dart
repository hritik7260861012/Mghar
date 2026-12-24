/// Central, compile-time configuration for MGARH.
///
/// Values that vary per environment are supplied with `--dart-define` so that
/// no secret ever lives in source control. See `.env.example` and
/// `docs/SUPABASE_SETUP.md` for the complete list.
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

  /// Supabase project URL, for example `https://abcdefgh.supabase.co`.
  static const String supabaseUrl = String.fromEnvironment(
    'MGARH_SUPABASE_URL',
    defaultValue: '',
  );

  /// Supabase anon (publishable) key. This is a public client key protected by
  /// Row Level Security; the service role secret must never be shipped in the
  /// app.
  static const String supabaseAnonKey = String.fromEnvironment(
    'MGARH_SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  /// Maximum accepted profile image size (5 MB).
  static const int maxImageBytes = 5 * 1024 * 1024;

  /// Maximum accepted verification document size (10 MB).
  static const int maxVerificationDocBytes = 10 * 1024 * 1024;
}
