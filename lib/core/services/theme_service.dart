import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static const String _themeKey = 'is_dark_mode';



  static Future<bool> getIsDarkMode() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_themeKey) ?? false;
  }



  static Future<void> saveTheme(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      _themeKey,
      isDarkMode,
    );
  }


  static Future<bool> toggleTheme(bool currentValue) async {
    final newValue = !currentValue;

    await saveTheme(newValue);

    return newValue;
  }
}