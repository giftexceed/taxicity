import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/providers/theme_notifier.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

bool isDarkMode(BuildContext context) {
  if (Theme.of(context).brightness == Brightness.light) {
    return false;
  } else {
    return true;
  }
}

class Globals {
  static ThemeMode themeMode = ThemeMode.light;
  static const Color lightColor = AppColors.white;
  static const darkColor = AppColors.black;
  static void initializeThemeMode(BuildContext context) {
    themeMode = Provider.of<ThemeNotifier>(context, listen: false).mode;
  }

  static Color getColor() {
    return themeMode == ThemeMode.light ? darkColor : lightColor;
  }

  static Color getInvertedColor() {
    return themeMode == ThemeMode.light ? lightColor : darkColor;
  }

  static Color initColor() {
    return themeMode == ThemeMode.light ? lightColor : darkColor;
  }

  static Size size(BuildContext context) {
    return MediaQuery.of(context).size;
  }
}
