import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tailorpro/theme/app_colors.dart';

class AppTextStyles {
  static const TextStyle appTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.5,
  );

  static const TextStyle tagline = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.8,
  );

  static TextStyle cursor = TextStyle(
    color: AppColors.cursorAccent,
    fontSize: 18,
    fontWeight: FontWeight.bold,
    shadows: [
      Shadow(blurRadius: 10, color: AppColors.cursorAccent.withOpacity(0.8)),
      Shadow(blurRadius: 20, color: AppColors.cursorAccent.withOpacity(0.5)),
    ],
  );

  static const TextStyle skipButton = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: AppColors.buttonText,
  );
  static final TextStyle heading1 = GoogleFonts.poppins(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static final body = GoogleFonts.poppins(
    fontSize: 16,
    color: AppColors.textPrimary,
  );

  static final button = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static final subtitle = GoogleFonts.poppins(
    fontSize: 14,
    color: AppColors.textSecondary,
  );

  static final TextStyle heading2 = GoogleFonts.poppins(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static final TextStyle heading3 = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  // ✅ Caption or small text
  static final TextStyle caption = GoogleFonts.poppins(
    fontSize: 13,
    color: AppColors.textSecondary,
  );
}

class RoleSelectionTextStyles {
  static const header = TextStyle(
    fontWeight: FontWeight.w800,
    color: Colors.white,
    height: 1.4,
    letterSpacing: 0.3,
  );

  static const cardTitle = TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    shadows: [
      Shadow(offset: Offset(0, 2), blurRadius: 6, color: Colors.black54),
    ],
  );

  static const cardDescription = TextStyle(
    color: Colors.white,
    fontSize: 13,
    shadows: [
      Shadow(offset: Offset(0, 1), blurRadius: 4, color: Colors.black54),
    ],
  );

  static const button = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    shadows: [
      Shadow(offset: Offset(0, 2), blurRadius: 6, color: Colors.black54),
    ],
  );

  static const link = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
    shadows: [
      Shadow(offset: Offset(0, 1), blurRadius: 4, color: Colors.black87),
    ],
  );
}
