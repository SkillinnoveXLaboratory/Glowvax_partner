import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Exact type roles from glow-wax.vercel.app
class AppTextStyles {
  AppTextStyles._();

  static TextStyle get _ui => GoogleFonts.manrope();
  static TextStyle get _display => GoogleFonts.cormorantGaramond();

  static TextStyle get displayLarge => _display.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: 0.01 * 34,
        height: 0.96,
      );

  static TextStyle get headlineLarge => _display.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: 0.01 * 26,
        height: 1.0,
      );

  static TextStyle get headlineMedium => _ui.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get titleLarge => _ui.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get titleMedium => _ui.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: 0.02 * 14,
      );

  static TextStyle get bodyLarge => _ui.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
        height: 1.8,
      );

  static TextStyle get bodyMedium => _ui.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.8,
      );

  static TextStyle get bodySmall => _ui.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted,
        height: 1.4,
      );

  /// `.site-button` label
  static TextStyle get labelLarge => _ui.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: AppColors.textOnGold,
        letterSpacing: 0.02 * 14,
        height: 1.0,
      );

  static TextStyle get labelMedium => _ui.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textMuted,
      );

  static TextStyle get price => _ui.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      );

  /// `.brand-wordmark` base
  static TextStyle get brandTitle => GoogleFonts.cinzel(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
        letterSpacing: 0.035 * 32,
        height: 0.94,
      );

  /// `.eyebrow` / `.section-kicker`
  static TextStyle get overline => _ui.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: AppColors.primary,
        letterSpacing: 0,
        height: 1.0,
      );
}
