import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/storage/token_storage.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/brand_wordmark.dart';
import '../../widgets/common/premium_background.dart';
import '../../widgets/common/service_image_card.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final storage = context.read<TokenStorage>();
    final auth = context.read<AuthProvider>();

    await Future.wait([
      Future.delayed(const Duration(milliseconds: 2000)),
      storage.init(),
    ]);

    if (!mounted) return;
    final restored = await auth.restoreSession();
    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      restored ? AppRoutes.main : AppRoutes.login,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PremiumBackground(
      useHeroImage: true,
      strongPurple: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  const BrandLockup(
                    markSize: 68,
                    wordmarkSize: 44,
                    showPartner: true,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    AppConstants.appTagline,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: const Color(0xE0FFFFFF),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 96,
                    // child: ListView(
                    //   scrollDirection: Axis.horizontal,
                    //   padding: const EdgeInsets.symmetric(horizontal: 20),
                    //   children: [
                    //     for (final item
                    //         in AppAssets.serviceCategories.take(4))
                    //       Padding(
                    //         padding: const EdgeInsets.only(right: 10),
                    //         child: SizedBox(
                    //           width: 110,
                    //           child: ServiceImageCard(
                    //             title: item.title,
                    //             imageAsset: item.image,
                    //             height: 96,
                    //           ),
                    //         ),
                    //       ),
                    //   ],
                    // ),
                  ),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
