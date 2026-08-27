import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';

/// Site `.brand-mark` — logo tile on charcoal with hairline border.
class BrandMark extends StatelessWidget {
  final double size;

  const BrandMark({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: AppDecorations.brandMark(size: size),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        AppAssets.logo,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const ColoredBox(
          color: AppColors.charcoalFixed,
          child: Icon(Icons.spa, color: AppColors.primary, size: 22),
        ),
      ),
    );
  }
}

/// Exact `.brand-wordmark`: Cinzel, GLOW gold + VAX purple.
class BrandWordmark extends StatelessWidget {
  final double fontSize;
  final bool hero;
  final MainAxisAlignment alignment;

  const BrandWordmark({
    super.key,
    this.fontSize = 32,
    this.hero = false,
    this.alignment = MainAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final base = GoogleFonts.cinzel(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: (hero ? 0.05 : 0.035) * fontSize,
      height: 0.94,
      color: Colors.white,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: alignment,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        _GradientSpan(
          text: 'GLOW',
          style: base,
          gradient: AppColors.goldGradient,
        ),
        _GradientSpan(
          text: 'VAX',
          style: base,
          gradient: AppColors.purpleGradient,
        ),
      ],
    );
  }
}

/// Logo + wordmark row matching site header.
class BrandLockup extends StatelessWidget {
  final double markSize;
  final double wordmarkSize;
  final bool showPartner;

  const BrandLockup({
    super.key,
    this.markSize = 42,
    this.wordmarkSize = 28,
    this.showPartner = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandMark(size: markSize),
            SizedBox(width: markSize >= 40 ? 12 : 10),
            BrandWordmark(fontSize: wordmarkSize),
          ],
        ),
        if (showPartner) ...[
          const SizedBox(height: 10),
          Text(
            'PARTNER',
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              letterSpacing: 0.08 * 13,
              height: 1,
            ),
          ),
        ],
      ],
    );
  }
}

class _GradientSpan extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Gradient gradient;

  const _GradientSpan({
    required this.text,
    required this.style,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Text(text, style: style),
    );
  }
}
