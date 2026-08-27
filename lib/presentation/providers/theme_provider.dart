import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging/app_logger.dart';
import '../../core/theme/app_colors.dart';

/// Persists and broadcasts light / dark / system appearance.
class ThemeProvider extends ChangeNotifier {
  static const _key = 'theme_mode';

  ThemeMode _mode = ThemeMode.system;
  bool _ready = false;

  ThemeMode get mode => _mode;
  bool get isDark => _resolveIsDark(_mode);
  bool get isReady => _ready;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedMode = prefs.getString(_key);
      _mode = _modeFromString(savedMode);
    } catch (e) {
      AppLogger.warning('Theme init failed: $e');
      _mode = ThemeMode.system;
    }

    _applyToAppColors();
    _ready = true;
    AppLogger.info('Theme ready (mode: ${_mode.name})', tag: 'Theme');
    notifyListeners();
  }

  Future<void> setDark(bool dark) async {
    await setMode(dark ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> toggle() async {
    await setMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }

  Future<void> setMode(ThemeMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    _applyToAppColors();
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, _mode.name);
    } catch (e) {
      AppLogger.warning('Theme save failed: $e');
    }
  }

  void _applyToAppColors() {
    AppColors.isDarkOverride = switch (_mode) {
      ThemeMode.light => false,
      ThemeMode.dark => true,
      ThemeMode.system => null,
    };
  }

  ThemeMode _modeFromString(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  bool _resolveIsDark(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return false;
      case ThemeMode.dark:
        return true;
      case ThemeMode.system:
        return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark;
    }
  }
}
