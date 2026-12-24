import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1B5FF0);
  static const Color primaryDark = Color(0xFF1549BE);
  static const Color primaryLight = Color(0xFFEBF1FE);
  static const Color primarySoft = Color(0xFFDCE7FE);

  // Light theme neutrals
  static const Color backgroundLight = Color(0xFFF6F8FC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceMutedLight = Color(0xFFF2F5FA);
  static const Color borderLight = Color(0xFFE3E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textMutedLight = Color(0xFF94A3B8);

  // Dark theme neutrals
  static const Color backgroundDark = Color(0xFF0B1220);
  static const Color surfaceDark = Color(0xFF131D31);
  static const Color surfaceMutedDark = Color(0xFF1A263D);
  static const Color borderDark = Color(0xFF24324D);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textMutedDark = Color(0xFF64748B);

  // Semantic colors
  static const Color activeBg = Color(0xFFDCFCE7);
  static const Color activeBgDark = Color(0xFF123524);
  static const Color activeText = Color(0xFF15803D);
  static const Color activeTextDark = Color(0xFF4ADE80);

  static const Color expiredBg = Color(0xFFFEE2E2);
  static const Color expiredBgDark = Color(0xFF3E1818);
  static const Color expiredText = Color(0xFFDC2626);
  static const Color expiredTextDark = Color(0xFFF87171);

  static const Color successBorder = Color(0xFFBBF7D0);
  static const Color successBorderDark = Color(0xFF1E4F33);
}

class AppPalette {
  const AppPalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primaryTint,
    required this.activeBg,
    required this.activeText,
    required this.expiredBg,
    required this.expiredText,
    required this.successBorder,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primaryTint;
  final Color activeBg;
  final Color activeText;
  final Color expiredBg;
  final Color expiredText;
  final Color successBorder;

  static AppPalette of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return const AppPalette(
        isDark: true,
        background: AppColors.backgroundDark,
        surface: AppColors.surfaceDark,
        surfaceMuted: AppColors.surfaceMutedDark,
        border: AppColors.borderDark,
        textPrimary: AppColors.textPrimaryDark,
        textSecondary: AppColors.textSecondaryDark,
        textMuted: AppColors.textMutedDark,
        primaryTint: Color(0xFF1A2C54),
        activeBg: AppColors.activeBgDark,
        activeText: AppColors.activeTextDark,
        expiredBg: AppColors.expiredBgDark,
        expiredText: AppColors.expiredTextDark,
        successBorder: AppColors.successBorderDark,
      );
    }
    return const AppPalette(
      isDark: false,
      background: AppColors.backgroundLight,
      surface: AppColors.surfaceLight,
      surfaceMuted: AppColors.surfaceMutedLight,
      border: AppColors.borderLight,
      textPrimary: AppColors.textPrimaryLight,
      textSecondary: AppColors.textSecondaryLight,
      textMuted: AppColors.textMutedLight,
      primaryTint: AppColors.primaryLight,
      activeBg: AppColors.activeBg,
      activeText: AppColors.activeText,
      expiredBg: AppColors.expiredBg,
      expiredText: AppColors.expiredText,
      successBorder: AppColors.successBorder,
    );
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: AppColors.backgroundLight,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          surface: AppColors.surfaceLight,
          onSurface: AppColors.textPrimaryLight,
          outline: AppColors.borderLight,
          error: AppColors.expiredText,
        ),
        dividerColor: AppColors.borderLight,
        splashFactory: InkRipple.splashFactory,
        fontFamilyFallback: const ['Roboto', 'Segoe UI', 'sans-serif'],
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: AppColors.backgroundDark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          surface: AppColors.surfaceDark,
          onSurface: AppColors.textPrimaryDark,
          outline: AppColors.borderDark,
          error: AppColors.expiredTextDark,
        ),
        dividerColor: AppColors.borderDark,
        splashFactory: InkRipple.splashFactory,
        fontFamilyFallback: const ['Roboto', 'Segoe UI', 'sans-serif'],
      );
}
