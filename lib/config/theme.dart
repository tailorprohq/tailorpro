import 'package:flutter/material.dart';
import 'package:tailorpro/theme/app_colors.dart';
import 'package:tailorpro/theme/app_text_styles.dart';

class AppTheme {
  // 🌞 Light Theme
  static final lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.backgroundLight,
    primaryColor: AppColors.buttonPrimary,
    colorScheme: const ColorScheme.light(
      primary: AppColors.buttonPrimary,
      secondary: AppColors.accent,
      background: AppColors.backgroundLight,
      surface: AppColors.backgroundLight,
      onPrimary: Colors.white,
      onSecondary: AppColors.textPrimary,
    ),
    textTheme: TextTheme(
      headlineLarge: AppTextStyles.heading1,
      headlineMedium: AppTextStyles.heading2,
      bodyLarge: AppTextStyles.body,
      labelLarge: AppTextStyles.button,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.buttonPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        textStyle: AppTextStyles.button,
      ),
    ),
  );

  // 🌚 Dark Theme (optional)
  static final darkTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.buttonPrimary,
      secondary: AppColors.accent,
      background: AppColors.backgroundDark,
      surface: AppColors.backgroundDark,
      onPrimary: Colors.white,
    ),
    textTheme: TextTheme(
      headlineLarge: AppTextStyles.heading1,
      headlineMedium: AppTextStyles.heading2,
      bodyLarge: AppTextStyles.body,
      labelLarge: AppTextStyles.button,
    ),
  );
}
