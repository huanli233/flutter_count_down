import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ThemeModeOption { system, light, dark }

final themeProvider =
    StateNotifierProvider<ThemeNotifier, ThemeModeOption>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeModeOption> {
  ThemeNotifier() : super(ThemeModeOption.system) {
    _loadTheme();
  }

  void _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeName =
        prefs.getString('themeMode') ?? ThemeModeOption.system.name;
    state = ThemeModeOption.values.firstWhere(
      (e) => e.name == themeName,
      orElse: () => ThemeModeOption.system,
    );
  }

  void setTheme(ThemeModeOption theme) async {
    if (state != theme) {
      state = theme;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('themeMode', theme.name);
    }
  }
}
