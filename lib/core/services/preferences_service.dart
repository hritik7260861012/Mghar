import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction over local persistence so tests never touch platform channels.
abstract interface class PreferencesService {
  bool? getBool(String key);
  String? getString(String key);
  Future<bool> setBool(String key, bool value);
  Future<bool> setString(String key, String value);
  Future<bool> remove(String key);
}

class PreferencesKeys {
  const PreferencesKeys._();

  static const String onboardingCompleted = 'mgarh.onboarding.completed';
  static const String onboardingVersion = 'mgarh.onboarding.version';
  static const String locale = 'mgarh.settings.locale';
  static const String themeMode = 'mgarh.settings.themeMode';
  static const String notificationsEnabled = 'mgarh.settings.notifications';
}

class SharedPreferencesService implements PreferencesService {
  SharedPreferencesService(this._prefs);

  final SharedPreferences _prefs;

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<bool> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<bool> remove(String key) => _prefs.remove(key);
}

/// In-memory implementation used by widget/unit tests.
class InMemoryPreferencesService implements PreferencesService {
  InMemoryPreferencesService([Map<String, Object>? initial])
    : _values = {...?initial};

  final Map<String, Object> _values;

  @override
  bool? getBool(String key) =>
      _values[key] is bool ? _values[key] as bool : null;

  @override
  String? getString(String key) =>
      _values[key] is String ? _values[key] as String : null;

  @override
  Future<bool> setBool(String key, bool value) async {
    _values[key] = value;
    return true;
  }

  @override
  Future<bool> setString(String key, String value) async {
    _values[key] = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    _values.remove(key);
    return true;
  }
}
