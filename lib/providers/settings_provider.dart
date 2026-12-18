import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// App preferences, saved on the device.
class SettingsProvider extends ChangeNotifier {
  bool _darkMode = false;
  bool _notifications = true;
  bool _biometric = false;
  String _language = 'en';

  bool get darkMode => _darkMode;
  bool get notifications => _notifications;
  bool get biometric => _biometric;
  String get language => _language;
  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  static const languages = {'en': 'English', 'am': 'Amharic', 'or': 'Oromo'};

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _darkMode = p.getString(AppConstants.themeKey) == 'dark';
    _notifications = p.getBool(AppConstants.notificationsKey) ?? true;
    _biometric = p.getBool(AppConstants.biometricKey) ?? false;
    _language = p.getString(AppConstants.languageKey) ?? 'en';
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(AppConstants.themeKey, value ? 'dark' : 'light');
  }

  Future<void> setNotifications(bool value) async {
    _notifications = value;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(AppConstants.notificationsKey, value);
  }

  Future<void> setBiometric(bool value) async {
    _biometric = value;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(AppConstants.biometricKey, value);
  }

  Future<void> setLanguage(String code) async {
    _language = code;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(AppConstants.languageKey, code);
  }
}
