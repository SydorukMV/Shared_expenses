import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  SettingsRepository(this._preferences);

  static const _themeModeKey = 'theme_mode';
  static const _lastEmailKey = 'last_email';

  final SharedPreferences _preferences;

  ThemeMode get themeMode {
    final name = _preferences.getString(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) {
    return _preferences.setString(_themeModeKey, mode.name);
  }

  String get lastEmail => _preferences.getString(_lastEmailKey) ?? '';

  Future<void> saveLastEmail(String email) {
    return _preferences.setString(_lastEmailKey, email);
  }
}
