import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../providers/shared_preferences_provider.dart';

part 'theme_provider.g.dart';

/// themeModeNotifierProvider manages the current theme configuration (light, dark, or system).
@riverpod
class ThemeModeNotifier extends _$ThemeModeNotifier {
  static const _themeKey = 'theme_mode';

  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedMode = prefs.getString(_themeKey);
    if (savedMode == null) {
      return ThemeMode.system;
    }
    return ThemeMode.values.firstWhere(
      (e) => e.name == savedMode,
      orElse: () => ThemeMode.system,
    );
  }

  /// Update the active theme mode and persist it.
  void setThemeMode(ThemeMode mode) {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setString(_themeKey, mode.name);
  }

  /// Toggle between light and dark modes and persist the preference.
  void toggle() {
    final currentTheme = state;
    // If system theme is selected, toggle to opposite of current brightness
    final nextMode = currentTheme == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setThemeMode(nextMode);
  }
}
