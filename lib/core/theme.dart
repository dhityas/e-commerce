import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData buildTidiartTheme() {
  final baseTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.warmWhite,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.mahoganyRed,
      onPrimary: Colors.white,
      secondary: AppColors.brassGold,
      onSecondary: AppColors.textPrimary,
      error: Color(0xFFBA1A1A),
      onError: Colors.white,
      surface: AppColors.warmWhite,
      onSurface: AppColors.textPrimary,
    ),
  );

  final interTextTheme = GoogleFonts.interTextTheme(baseTheme.textTheme);
  final playfairTextTheme = GoogleFonts.playfairDisplayTextTheme(
    interTextTheme,
  );

  final textTheme = interTextTheme.copyWith(
    headlineLarge: playfairTextTheme.headlineLarge?.copyWith(
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
      height: 1.2,
    ),
    headlineMedium: playfairTextTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
      height: 1.2,
    ),
    titleLarge: playfairTextTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    bodyLarge: interTextTheme.bodyLarge?.copyWith(
      color: AppColors.textPrimary,
      height: 1.5,
    ),
    bodyMedium: interTextTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
      height: 1.5,
    ),
    labelLarge: interTextTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
    ),
  );

  return baseTheme.copyWith(
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.warmWhite,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.textPrimary,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      hintStyle: textTheme.bodyMedium,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.borderSoft),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.borderSoft),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.brassGold, width: 1.2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.mahoganyRed,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.mahoganyRed,
        side: const BorderSide(color: AppColors.mahoganyRed),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: textTheme.labelLarge,
      ),
    ),
    chipTheme: baseTheme.chipTheme.copyWith(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(40),
        side: const BorderSide(color: AppColors.borderSoft),
      ),
      labelStyle: textTheme.bodySmall?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      side: const BorderSide(color: AppColors.borderSoft),
    ),
  );
}
