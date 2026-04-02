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

class AppDarkColors {
  static const Color primary = Color(0xFF9F67FF);
  static const Color primaryDark = Color(0xFF7C3AED);
  static const Color primaryDeep = Color(0xFFD8B4FE);
  static const Color primaryLight = Color(0xFF2D1F45);
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFF5D97E);
  static const Color background = Color(0xFF0F0A1E);
  static const Color surface = Color(0xFF1A1035);
  static const Color border = Color(0xFF2D1F45);
  static const Color textPrimary = Color(0xFFF3E8FF);
  static const Color textSecondary = Color(0xFFB8A9D0);
  static const Color textMuted = Color(0xFF6B5B8A);
  static const Color priorityHigh = Color(0xFF9F67FF);
  static const Color priorityHighBg = Color(0xFF2D1F45);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityMediumBg = Color(0xFF2D2000);
  static const Color priorityLow = Color(0xFF10B981);
  static const Color priorityLowBg = Color(0xFF002D1F);
}

class RameColors {
  final bool isDark;
  const RameColors(this.isDark);

  Color get primary =>
      isDark ? AppDarkColors.primary : AppColors.primary;
  Color get primaryDark =>
      isDark ? AppDarkColors.primaryDark : AppColors.primaryDark;
  Color get primaryDeep =>
      isDark ? AppDarkColors.primaryDeep : AppColors.primaryDeep;
  Color get primaryLight =>
      isDark ? AppDarkColors.primaryLight : AppColors.primaryLight;
  Color get gold => AppColors.gold;
  Color get goldLight => AppColors.goldLight;
  Color get background =>
      isDark ? AppDarkColors.background : AppColors.background;
  Color get surface =>
      isDark ? AppDarkColors.surface : AppColors.surface;
  Color get border =>
      isDark ? AppDarkColors.border : AppColors.border;
  Color get textPrimary =>
      isDark ? AppDarkColors.textPrimary : AppColors.textPrimary;
  Color get textSecondary =>
      isDark ? AppDarkColors.textSecondary : AppColors.textSecondary;
  Color get textMuted =>
      isDark ? AppDarkColors.textMuted : AppColors.textMuted;
  Color get priorityHigh =>
      isDark ? AppDarkColors.priorityHigh : AppColors.priorityHigh;
  Color get priorityHighBg =>
      isDark ? AppDarkColors.priorityHighBg : AppColors.priorityHighBg;
  Color get priorityMedium =>
      isDark ? AppDarkColors.priorityMedium : AppColors.priorityMedium;
  Color get priorityMediumBg =>
      isDark
          ? AppDarkColors.priorityMediumBg
          : AppColors.priorityMediumBg;
  Color get priorityLow =>
      isDark ? AppDarkColors.priorityLow : AppColors.priorityLow;
  Color get priorityLowBg =>
      isDark ? AppDarkColors.priorityLowBg : AppColors.priorityLowBg;
}

extension RameColorsExtension on BuildContext {
  RameColors get colors {
    final isDark = Theme.of(this).brightness == Brightness.dark;
    return RameColors(isDark);
  }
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

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppDarkColors.primary,
        brightness: Brightness.dark,
        primary: AppDarkColors.primary,
        secondary: AppDarkColors.gold,
        surface: AppDarkColors.surface,
      ),
      scaffoldBackgroundColor: AppDarkColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardTheme(
        color: AppDarkColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppDarkColors.border),
        ),
      ),
    );
  }
}