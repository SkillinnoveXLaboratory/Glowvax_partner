import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppDecorations {
  AppDecorations._();

  /// `.service-card` / `.feature-card`
  static const double cardRadius = 8.0;

  /// `.app-feature-card` mobile
  static const double cardRadiusLg = 22.0;

  /// `.site-button`
  static const double buttonRadius = 999.0;

  /// `.contact-form input`
  static const double inputRadius = 18.0;

  static const double brandMarkRadius = 12.0;
  static const double bottomNavRadius = 0.0;

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: AppColors.isDark ? 0.35 : 0.06),
          blurRadius: AppColors.isDark ? 16 : 12,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> get glowShadow => [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.18),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: AppColors.secondary.withValues(alpha: 0.12),
          blurRadius: 32,
          offset: const Offset(0, 12),
        ),
      ];

  /// Site CTA has no drop shadow — keep empty for parity.
  static List<BoxShadow> get buttonShadow => const [];

  static BoxDecoration premiumCard({Color? color, Gradient? gradient}) {
    final useGlass = gradient == null && color == null && AppColors.isDark;
    return BoxDecoration(
      color: useGlass
          ? null
          : (gradient == null ? (color ?? AppColors.surface) : null),
      gradient: gradient ?? (useGlass ? AppColors.glassGradient : null),
      borderRadius: BorderRadius.circular(cardRadiusLg),
      border: Border.all(
        color: AppColors.isDark
            ? const Color(0x14FFFFFF)
            : const Color(0x1A000000),
      ),
      boxShadow: AppColors.isDark ? null : cardShadow,
    );
  }

  static BoxDecoration glassCard() {
    return BoxDecoration(
      gradient: AppColors.isDark
          ? AppColors.glassGradient
          : const LinearGradient(
              colors: [Color(0xCCFFFFFF), Color(0x99FFFFFF)],
            ),
      borderRadius: BorderRadius.circular(cardRadiusLg),
      border: Border.all(
        color: AppColors.isDark
            ? const Color(0x14FFFFFF)
            : const Color(0x1A000000),
      ),
    );
  }

  static BoxDecoration heroCard() {
    return BoxDecoration(
      gradient: AppColors.isDark
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0x14FFFFFF), Color(0x08FFFFFF)],
            )
          : AppColors.heroGradient,
      borderRadius: BorderRadius.circular(cardRadiusLg),
      border: Border.all(
        color: AppColors.isDark
            ? const Color(0x14FFFFFF)
            : AppColors.primary.withValues(alpha: 0.28),
      ),
    );
  }

  static BoxDecoration goldBadge() {
    return BoxDecoration(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(999),
    );
  }

  static BoxDecoration navBar() {
    return BoxDecoration(
      color: AppColors.background,
      border: Border(top: BorderSide(color: AppColors.line, width: 0.5)),
    );
  }

  static BoxDecoration searchBar() {
    return BoxDecoration(
      color: AppColors.isDark
          ? const Color(0x0AFFFFFF)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(inputRadius),
      border: Border.all(
        color: AppColors.isDark
            ? const Color(0x1AFFFFFF)
            : const Color(0x1A000000),
      ),
    );
  }

  static BoxDecoration goldCircleOutline() {
    return BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.charcoal,
      border: Border.all(color: AppColors.primary, width: 1.5),
    );
  }

  static BoxDecoration brandMark({double size = 42}) {
    return BoxDecoration(
      color: AppColors.charcoalFixed,
      borderRadius: BorderRadius.circular(brandMarkRadius),
      border: Border.all(color: const Color(0x14FFFFFF)),
    );
  }

  static ShapeBorder bottomSheetShape() {
    return const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    );
  }
}
