import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get _baseBangla => GoogleFonts.tiroBangla();

  // App bar title
  static TextStyle get appBarTitle => _baseBangla.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      );

  // Body text
  static TextStyle get bodyMedium => _baseBangla.copyWith(
        fontSize: 14,
        color: AppColors.textPrimary,
      );

  static TextStyle get bodySmall => _baseBangla.copyWith(
        fontSize: 12,
        color: AppColors.textSecondary,
      );

  // Hint text
  static TextStyle get hint => _baseBangla.copyWith(
        fontSize: 14,
        color: AppColors.textHint,
      );

  // Navigation label
  static TextStyle get navLabel => _baseBangla.copyWith(
        fontSize: 11,
        color: AppColors.textSecondary,
      );

  static TextStyle get navLabelActive => _baseBangla.copyWith(
        fontSize: 11,
        color: AppColors.primary,
      );
}
