import 'package:flutter/material.dart';

/// Exact tokens from https://glow-wax.vercel.app/ CSS `:root` + brand rules.
class AppColors {
  AppColors._();

  // --lime / brand
  static const Color primary = Color(0xFFD6A23D);
  static const Color primaryDark = Color(0xFF8A5619);
  static const Color primaryLight = Color(0xFFF5D48B);
  static const Color secondary = Color(0xFFB46CFF);
  static const Color secondaryDark = Color(0xFF8B43E4);
  static const Color secondaryLight = Color(0xFFDEA6FF);
  static const Color rose = Color(0xFFE10062); // --pink
  static const Color accent = Color(0xFFF1C86F);
  static const Color orange = Color(0xFFFF5A1F);
  static const Color lime = Color(0xFFD6A23D);

  // Fixed tokens from site
  static const Color ink = Color(0xFF050505);
  static const Color paper = Color(0xFFFFFFFF);
  static const Color softCream = Color(0xFFF3F3F0);
  static const Color mutedFixed = Color(0xFFA9A9A9);
  static const Color lineDarkFixed = Color(0x24FFFFFF);
  static const Color charcoalFixed = Color(0xFF111111);
  static const Color footer = Color(0xFF080808);
  static const Color serviceSurface = Color(0xFF171717);
  static const Color bodyCopy = Color(0xFFC9C9C9);
  static const Color bodyCopyLight = Color(0xE0FFFFFF);
  static const Color whyCopy = Color(0xFF3F3F3F);
  static const Color lightSectionCopy = Color(0xFF4B4B4B);

  // Adaptive surfaces — dark leans into purple features atmosphere
  static Color get background =>
      isDark ? const Color(0xFF18091F) : softCream;
  static Color get backgroundTint =>
      isDark ? const Color(0xFF080808) : const Color(0xFFECECE8);
  static Color get charcoal => isDark ? charcoalFixed : const Color(0xFFE8E8E4);
  static Color get surface => isDark ? serviceSurface : paper;
  static Color get surfaceElevated =>
      isDark ? const Color(0xFF0E0E0E) : const Color(0xFFF7F7F4);
  static Color get soft => softCream;
  static Color get cardBorder =>
      isDark ? lineDarkFixed : const Color(0x1A000000);
  static Color get line => isDark ? lineDarkFixed : const Color(0x1A111111);

  static Color get textPrimary => isDark ? paper : charcoalFixed;
  static Color get textSecondary => isDark ? bodyCopy : const Color(0xFF5C5C5C);
  static Color get textMuted => isDark ? mutedFixed : const Color(0xFF8A8A8A);
  static Color get textHint =>
      isDark ? const Color(0xFF666666) : const Color(0xFF9A9A9A);
  static const Color textOnDark = paper;
  static const Color textOnGold = ink;
  static const Color textOnCream = whyCopy;

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFE6A817);
  static const Color error = Color(0xFFE05252);
  static const Color info = Color(0xFF5C7FD6);
  static const Color gold = lime;
  static const Color goldLight = Color(0xFFF9E4A8);
  static const Color purple = secondary;
  static const Color rating = lime;

  /// Exact `.brand-gold`
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFF9E4A8),
      Color(0xFFF1C86F),
      Color(0xFFD89B3F),
      Color(0xFF8A5619),
    ],
    stops: [0.0, 0.24, 0.56, 1.0],
  );

  /// Exact `.brand-purple`
  static const LinearGradient purpleGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFF0D5FF),
      Color(0xFFDEA6FF),
      Color(0xFFC26FFF),
      Color(0xFF8B43E4),
    ],
    stops: [0.0, 0.24, 0.60, 1.0],
  );

  /// Exact `--brand-gradient`
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFF5D48B),
      Color(0xFFD7A24F),
      Color(0xFFB46CFF),
      Color(0xFFB46CFF),
    ],
    stops: [0.0, 0.40, 0.45, 1.0],
  );

  static const LinearGradient roseGradient = brandGradient;
  static const LinearGradient primaryGradient = goldGradient;
  static const LinearGradient navActiveGradient = goldGradient;

  /// Site CTA is solid lime — keep a subtle gold wash only for badges/icons.
  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF4D58D), Color(0xFFD6A23D)],
  );

  /// `.app-features-section` atmosphere
  static const LinearGradient featuresAtmosphere = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF18091F), Color(0xFF291035), Color(0xFF1A0A24)],
    stops: [0.0, 0.52, 1.0],
  );

  static LinearGradient get pageGradient => LinearGradient(
        colors: isDark
            ? const [ink, Color(0xFF0A0A0A), ink]
            : const [softCream, Color(0xFFECECE8), softCream],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );

  static LinearGradient get heroGradient => LinearGradient(
        colors: isDark
            ? const [serviceSurface, Color(0xFF0E0E0E)]
            : const [paper, softCream],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get cardGradient => LinearGradient(
        colors: isDark
            ? const [Color(0xFF1A1A1A), serviceSurface]
            : const [paper, Color(0xFFF7F7F4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  /// Exact glass: `linear-gradient(#ffffff14,#ffffff08)`
  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x14FFFFFF), Color(0x08FFFFFF)],
  );

  static LinearGradient get bannerOverlay => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Color(0xCC050505)],
      );

  /// Mobile hero scrim from site
  static const LinearGradient heroScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x85050505), Color(0x47050505), Color(0x1A050505)],
    stops: [0.0, 0.58, 1.0],
  );

  // Adaptive brightness detection - can be overridden by ThemeProvider.
  static bool? _isDarkOverride;

  static set isDarkOverride(bool? value) {
    _isDarkOverride = value;
  }

  static bool get isDark {
    final override = _isDarkOverride;
    if (override != null) return override;
    try {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    } catch (_) {
      return true;
    }
  }
}
