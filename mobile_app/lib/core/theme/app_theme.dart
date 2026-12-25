import 'package:flutter/material.dart';

/// Approved Figma Design Tokens & Material 3 Theme for Citizen Complaint System.
class AppTheme {
  static const Color punjabGreen = Color(0xFF08613F);
  static const Color punjabDeepGreen = Color(0xFF06452F);
  static const Color punjabGold = Color(0xFFD6AB4A);
  static const Color punjabBackground = Color(0xFFF4F7F4);
  static const Color ink = Color(0xFF1C2B23);
  static const Color muted = Color(0xFF68766E);
  static const Color cardBorder = Color(0xFFE0E8E1);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: punjabGreen,
        primary: punjabGreen,
        secondary: punjabGold,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: punjabBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: punjabGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: punjabGreen, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: punjabGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: punjabDeepGreen,
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: punjabGreen),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
