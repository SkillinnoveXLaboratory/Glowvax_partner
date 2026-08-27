import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_assets.dart';

/// Website atmosphere:
/// Dark → purple/gold radials over ink (`app-features-section`)
/// Optional hero photo (`Background.png`) for auth/marketing surfaces
class PremiumBackground extends StatelessWidget {
  final Widget child;
  final bool useHeroImage;
  final bool strongPurple;

  const PremiumBackground({
    super.key,
    required this.child,
    this.useHeroImage = false,
    this.strongPurple = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (useHeroImage && isDark)
          const _HeroPhotoBackdrop()
        else if (isDark)
          _DarkAtmosphere(strongPurple: strongPurple)
        else
          const _LightAtmosphere(),
        child,
      ],
    );
  }
}

class _HeroPhotoBackdrop extends StatelessWidget {
  const _HeroPhotoBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          AppAssets.background,
          fit: BoxFit.cover,
          alignment: const Alignment(0.35, 0),
          errorBuilder: (_, __, ___) =>
              const ColoredBox(color: AppColors.ink),
        ),
        // Purple wash over photo so brand violet is always present
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xCC18091F),
                AppColors.ink.withValues(alpha: 0.55),
                const Color(0x991A0A24),
              ],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.heroScrim),
        ),
        Positioned(
          top: -40,
          right: -20,
          child: _blob(200, const Color(0x55B46CFF)),
        ),
        Positioned(
          bottom: 60,
          left: -30,
          child: _blob(160, const Color(0x40D6A23D)),
        ),
      ],
    );
  }
}

class _DarkAtmosphere extends StatelessWidget {
  final bool strongPurple;
  const _DarkAtmosphere({required this.strongPurple});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Exact features-section base
        const DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.featuresAtmosphere),
        ),
        Positioned(
          top: -20,
          left: -40,
          child: _blob(280, Color(strongPurple ? 0x66B46CFF : 0x42B46CFF)),
        ),
        Positioned(
          top: 120,
          right: -50,
          child: _blob(220, const Color(0x40D6A23D)),
        ),
        Positioned(
          bottom: -20,
          left: 40,
          child: _blob(200, const Color(0x55B46CFF)),
        ),
        Positioned(
          bottom: 180,
          right: 10,
          child: _blob(140, const Color(0x338B43E4)),
        ),
        Positioned(
          top: 74,
          left: -80,
          child: _ring(220, const Color(0x40B46CFF)),
        ),
        Positioned(
          bottom: 34,
          right: -70,
          child: _ring(180, const Color(0x33D6A23D)),
        ),
      ],
    );
  }
}

class _LightAtmosphere extends StatelessWidget {
  const _LightAtmosphere();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.softCream),
        Positioned(
          top: -40,
          right: -20,
          child: _blob(200, AppColors.secondary.withValues(alpha: 0.12)),
        ),
        Positioned(
          bottom: 80,
          left: -30,
          child: _blob(180, AppColors.primary.withValues(alpha: 0.10)),
        ),
      ],
    );
  }
}

Widget _blob(double size, Color color) {
  return IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    ),
  );
}

Widget _ring(double size, Color color) {
  return IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color),
      ),
    ),
  );
}
