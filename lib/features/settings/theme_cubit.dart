import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/settings_repository.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._settingsRepository) : super(_settingsRepository.themeMode);

  final SettingsRepository _settingsRepository;

  Future<void> changeThemeMode(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    await _settingsRepository.saveThemeMode(mode);
  }
}

extension ThemeModeLabel on ThemeMode {
  String get label => switch (this) {
    ThemeMode.system => 'Як у системі',
    ThemeMode.light => 'Світла',
    ThemeMode.dark => 'Темна',
  };

  IconData get icon => switch (this) {
    ThemeMode.system => Icons.brightness_auto,
    ThemeMode.light => Icons.light_mode,
    ThemeMode.dark => Icons.dark_mode,
  };
}
