import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF7C3AED);
  static const Color primaryDark = Color(0xFF6D28D9);
  static const Color primaryDeep = Color(0xFF4C1D95);
  static const Color primaryLight = Color(0xFFF3E8FF);
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFF5D97E);
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFFAF7FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE9D5FF);
  static const Color textPrimary = Color(0xFF1E1B4B);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color priorityHigh = Color(0xFF7C3AED);
  static const Color priorityHighBg = Color(0xFFF3E8FF);
  static const Color priorityMedium = Color(0xFFD97706);
  static const Color priorityMediumBg = Color(0xFFFEF3C7);
  static const Color priorityLow = Color(0xFF059669);
  static const Color priorityLowBg = Color(0xFFECFDF5);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        secondary: AppColors.gold,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardTheme(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}