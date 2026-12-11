import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  bool _bookingRemindersEnabled = true;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get bookingRemindersEnabled => _bookingRemindersEnabled;

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final modeValue = prefs.getString(AppConstants.prefThemeMode) ?? 'light';
    _themeMode = modeValue == 'dark' ? ThemeMode.dark : ThemeMode.light;
    _bookingRemindersEnabled =
        prefs.getBool(AppConstants.prefBookingReminders) ?? true;
    await prefs.setString(
      AppConstants.prefLastOpened,
      DateTime.now().toIso8601String(),
    );
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefThemeMode,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<void> setBookingReminders(bool enabled) async {
    _bookingRemindersEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefBookingReminders, enabled);
  }
}
