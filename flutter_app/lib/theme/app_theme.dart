import 'package:flutter/material.dart';

class AltraColors {
  static const ink = Color(0xFF20201E);
  static const muted = Color(0xFF77756F);
  static const orange = Color(0xFFFF5C00);
  static const cream = Color(0xFFFFF8F0);
  static const paper = Color(0xFFFFFFFF);
  static const line = Color(0xFFECE8E2);
  static const green = Color(0xFF378465);
  static const paleGreen = Color(0xFFEAF5EC);
  static const paleOrange = Color(0xFFFFEBDD);
  static const lilac = Color(0xFFF0EDFA);
}

ThemeData buildAltraTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AltraColors.orange,
    brightness: Brightness.light,
    surface: AltraColors.cream,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AltraColors.cream,
    fontFamily: 'Inter',
    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1.25, color: AltraColors.ink),
      headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.7, color: AltraColors.ink),
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: AltraColors.ink),
      titleMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AltraColors.ink),
      bodyLarge: TextStyle(fontSize: 14, height: 1.5, color: AltraColors.ink),
      bodyMedium: TextStyle(fontSize: 12, height: 1.5, color: AltraColors.muted),
      labelLarge: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.1),
    ),
    dividerColor: AltraColors.line,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AltraColors.paper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AltraColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AltraColors.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AltraColors.orange, width: 1.5)),
    ),
  );
}
