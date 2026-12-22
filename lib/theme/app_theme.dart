import 'package:flutter/material.dart';

/// Locked ZoolFast brand palette and theme helpers.
class AppColors {
  const AppColors._();

  static const Color yellow = Color(0xFFFFD700);
  static const Color yellowSoft = Color(0xFFFFF4B8);
  static const Color black = Color(0xFF000000);
  static const Color charcoal = Color(0xFF1A1A1A);
  static const Color redPin = Color(0xFFD62828);
  static const Color surface = Color(0xFFF7F7F5);
  static const Color white = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFF6B7280);
  static const Color success = Color(0xFF15803D);
  static const Color border = Color(0xFFE5E7EB);
}

class AppTheme {
  const AppTheme._();

  static ThemeData buildLightTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.yellow,
      brightness: Brightness.light,
      primary: AppColors.black,
      onPrimary: AppColors.yellow,
      secondary: AppColors.yellow,
      onSecondary: AppColors.black,
      error: AppColors.redPin,
      surface: AppColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.yellow,
        foregroundColor: AppColors.black,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.black,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
        iconTheme: IconThemeData(color: AppColors.black),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.charcoal,
        contentTextStyle: TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.black, width: 1.5),
        ),
      ),
    );
  }
}
