import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../providers/shared_preferences.dart';

part 'theme_mode_provider.g.dart';

final _prefsKey = SharedPreferencesKeys.themeMode.name;

@Riverpod(keepAlive: true)
class AppThemeMode extends _$AppThemeMode {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider).value;
    if (prefs == null) return ThemeMode.system;

    final stored = prefs.getString(_prefsKey);
    return switch (stored) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;

    final prefs = ref.read(sharedPreferencesProvider).value;
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    await prefs?.setString(_prefsKey, value);
  }

  /// Cycles through system, dark, light, system.
  Future<void> cycle() async {
    final next = switch (state) {
      ThemeMode.system => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.light => ThemeMode.system,
    };
    await setMode(next);
  }
}
