import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/providers/theme_notifier.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

// ===== LABEL STYLES =====
TextStyle labelLarge(BuildContext context) {
  final color = getTextColor(context);
  final height = MediaQuery.of(context).size.height;

  return GoogleFonts.poppins(
    textStyle: TextStyle(
      fontSize: height * 0.018,
      fontWeight: FontWeight.normal,
      color: color,
    ),
  );
}

TextStyle labelMedium(BuildContext context) {
  final color = getTextColor(context);
  final height = MediaQuery.of(context).size.height;

  return GoogleFonts.poppins(
    textStyle: TextStyle(
      fontSize: height * 0.015,
      fontWeight: FontWeight.normal,
      wordSpacing: 2,
      color: color,
    ),
  );
}

TextStyle labelSmall(BuildContext context) {
  final color = getTextColor(context);
  final height = MediaQuery.of(context).size.height;

  return GoogleFonts.poppins(
    textStyle: TextStyle(
      fontSize: height * 0.013,
      fontWeight: FontWeight.normal,
      wordSpacing: 2,
      color: color,
    ),
  );
}

// ===== HEADER STYLES =====
TextStyle headerLarge(BuildContext context) {
  final color = getTextColor(context);
  final height = MediaQuery.of(context).size.height;

  return GoogleFonts.poppins(
    wordSpacing: 2,
    textStyle: TextStyle(
      fontSize: height * 0.025,
      fontWeight: FontWeight.bold,
      color: color,
    ),
  );
}

TextStyle headerMedium(BuildContext context) {
  final color = getTextColor(context);
  final height = MediaQuery.of(context).size.height;

  return GoogleFonts.poppins(
    wordSpacing: 2,
    textStyle: TextStyle(
      fontSize: height * 0.022,
      fontWeight: FontWeight.bold,
      color: color,
    ),
  );
}

TextStyle headerSmall(BuildContext context) {
  final color = getTextColor(context);
  final height = MediaQuery.of(context).size.height;

  return GoogleFonts.poppins(
    wordSpacing: 2,
    textStyle: TextStyle(
      fontSize: height * 0.019,
      fontWeight: FontWeight.bold,
      color: color,
    ),
  );
}

// ===== BODY STYLES =====
TextStyle bodyLarge(BuildContext context) {
  final color = getTextColor(context);
  final height = MediaQuery.of(context).size.height;

  return GoogleFonts.aBeeZee(
    textStyle: TextStyle(
      fontSize: height * 0.019,
      fontWeight: FontWeight.w600,
      color: color,
    ),
  );
}

TextStyle bodyMedium(BuildContext context) {
  final color = getTextColor(context);
  final height = MediaQuery.of(context).size.height;

  return TextStyle(
    fontSize: height * 0.017,
    fontWeight: FontWeight.w600,
    color: color,
  );
}

TextStyle bodySmall(BuildContext context) {
  final color = getTextColor(context);
  final height = MediaQuery.of(context).size.height;

  return GoogleFonts.poppins(
    wordSpacing: 2,
    textStyle: TextStyle(
      fontSize: height * 0.015,
      fontWeight: FontWeight.w400,
      color: color,
    ),
  );
}

// ===== TAB STYLES =====
TextStyle tabStyle(BuildContext context) {
  final color = getTextColor(context);
  ;
  final height = MediaQuery.of(context).size.height;

  return GoogleFonts.poppins(
    wordSpacing: 2,
    textStyle: TextStyle(
      fontSize: height * 0.017,
      fontWeight: FontWeight.bold,
      color: color,
    ),
  );
}

extension TextStyleInversion on TextStyle {
  TextStyle invert(BuildContext context) {
    final isDark =
        Provider.of<ThemeNotifier>(context, listen: false).mode ==
        ThemeMode.dark;
    final invertedColor = isDark ? AppColors.black : AppColors.white;
    return GoogleFonts.poppins(
      textStyle: this,
    ).copyWith(color: invertedColor, fontSize: 13, fontWeight: FontWeight.bold);
  }
}

Color getTextColor(BuildContext context) {
  final theme = Provider.of<ThemeNotifier>(context, listen: false).mode;
  return theme == ThemeMode.dark ? AppColors.white : AppColors.black;
}
