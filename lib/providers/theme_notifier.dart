import 'package:taxicity/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final themeNotifierProvider = ChangeNotifierProvider<ThemeNotifier>(
  create: (_) => ThemeNotifier(),
);

class ThemeNotifier extends ChangeNotifier {
  ThemeMode _mode;
  ThemeData? _themeData;
  ThemeNotifier({ThemeMode mode = ThemeMode.light}) : _mode = mode, super() {
    getTheme();
  }
  ThemeData? get themeData => _themeData;
  ThemeMode get mode => _mode;
  void getTheme() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('theme');
    if (theme == 'dark') {
      _mode = ThemeMode.dark;
      _themeData = ThemeData(
        appBarTheme: AppBarTheme(backgroundColor: AppColors.black),
        scaffoldBackgroundColor: AppColors.black,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: const MaterialColor(0xFF000000, {
            50: Color(0xFF000000),
            100: Color(0xFF000000),
            200: Color(0xFF000000),
            300: Color(0xFF000000),
            400: Color(0xFF000000),
            500: Color(0xFF000000),
            600: Color(0xFF000000),
            700: Color(0xFF000000),
            800: Color(0xFF000000),
            900: Color(0xFF000000),
          }),
        ),
      );
    } else {
      _mode = ThemeMode.light;
      _themeData = ThemeData(
        appBarTheme: AppBarTheme(backgroundColor: AppColors.white),
        scaffoldBackgroundColor: AppColors.white,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: const MaterialColor(0xFFF8F4F4, {
            50: Color(0xFFF8F4F4),
            100: Color(0xFFF8F4F4),
            200: Color(0xFFF8F4F4),
            300: Color(0xFFF8F4F4),
            400: Color(0xFFF8F4F4),
            500: Color(0xFFF8F4F4),
            600: Color(0xFFF8F4F4),
            700: Color(0xFFF8F4F4),
            800: Color(0xFFF8F4F4),
            900: Color(0xFFF8F4F4),
          }),
        ),
      );
    }

    notifyListeners();
  }

  void toggleTheme() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (_mode == ThemeMode.light) {
      _mode = ThemeMode.dark;
      _themeData = ThemeData(
        scaffoldBackgroundColor: AppColors.black,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: const MaterialColor(0xFF000000, {
            50: Color(0xFF000000),
            100: Color(0xFF000000),
            200: Color(0xFF000000),
            300: Color(0xFF000000),
            400: Color(0xFF000000),
            500: Color(0xFF000000),
            600: Color(0xFF000000),
            700: Color(0xFF000000),
            800: Color(0xFF000000),
            900: Color(0xFF000000),
          }),
        ),
      );
      prefs.setString('theme', 'dark');
    } else {
      _mode = ThemeMode.light;

      _themeData = ThemeData(
        scaffoldBackgroundColor: AppColors.white,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: const MaterialColor(0xFFF8F4F4, {
            50: Color(0xFFF8F4F4),
            100: Color(0xFFF8F4F4),
            200: Color(0xFFF8F4F4),
            300: Color(0xFFF8F4F4),
            400: Color(0xFFF8F4F4),
            500: Color(0xFFF8F4F4),
            600: Color(0xFFF8F4F4),
            700: Color(0xFFF8F4F4),
            800: Color(0xFFF8F4F4),
            900: Color(0xFFF8F4F4),
          }),
        ),
      );
      prefs.setString('theme', 'light');
    }

    notifyListeners();
  }
}

// const Color.fromARGB(255, 9, 20, 0)
