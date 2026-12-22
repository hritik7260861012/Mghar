import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/services/preferences_service.dart';

/// Owns language, theme and onboarding preferences with local persistence.
class AppSettingsController extends ChangeNotifier {
  AppSettingsController(this._preferences) {
    _restore();
  }

  final PreferencesService _preferences;

  AppLanguage _language = AppLanguage.english;
  ThemeMode _themeMode = ThemeMode.system;
  bool _onboardingCompleted = false;
  bool _notificationsEnabled = true;
  bool _restored = false;

  AppLanguage get language => _language;
  Locale get locale => _language.locale;
  ThemeMode get themeMode => _themeMode;
  bool get onboardingCompleted => _onboardingCompleted;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get isRestored => _restored;

  void _restore() {
    _language = AppLanguage.fromCode(
      _preferences.getString(PreferencesKeys.locale),
    );
    _themeMode = _themeModeFromString(
      _preferences.getString(PreferencesKeys.themeMode),
    );
    _onboardingCompleted =
        _preferences.getBool(PreferencesKeys.onboardingCompleted) ?? false;
    _notificationsEnabled =
        _preferences.getBool(PreferencesKeys.notificationsEnabled) ?? true;
    _restored = true;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language, {bool persist = true}) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();
    if (persist) {
      await _preferences.setString(PreferencesKeys.locale, language.code);
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _preferences.setString(
      PreferencesKeys.themeMode,
      _themeModeToString(mode),
    );
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    if (_notificationsEnabled == enabled) return;
    _notificationsEnabled = enabled;
    notifyListeners();
    await _preferences.setBool(PreferencesKeys.notificationsEnabled, enabled);
  }

  Future<void> completeOnboarding() async {
    if (_onboardingCompleted) return;
    _onboardingCompleted = true;
    notifyListeners();
    await _preferences.setBool(PreferencesKeys.onboardingCompleted, true);
  }

  static ThemeMode _themeModeFromString(String? value) => switch (value) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  static String _themeModeToString(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
    ThemeMode.system => 'system',
  };
}
