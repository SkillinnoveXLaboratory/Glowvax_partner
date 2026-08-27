import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/routes/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/premium_card.dart';
import '../../widgets/common/premium_background.dart';
import '../../widgets/common/brand_wordmark.dart';
import '../../widgets/common/service_image_card.dart';
import '../../../core/utils/formatters.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.sendOtp(_phoneController.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushNamed(context, AppRoutes.otp);
    } else if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PremiumBackground(
      useHeroImage: true,
      strongPurple: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Center(
                    child: BrandLockup(
                      markSize: 56,
                      wordmarkSize: 36,
                      showPartner: true,
                    ),
                  ),
                   const SizedBox(height: 28),
                  Text('Premium beauty booking', style: AppTextStyles.overline),
                  const SizedBox(height: 8),
                  // BrandWordmark(fontSize: 42, hero: true, alignment: MainAxisAlignment.start),
                  // const SizedBox(height: 10),
                  Text(
                    'Discover trusted salons, spas, and beauty professionals — manage your partner business with the same GLOWVAX experience.',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isDark
                          ? const Color(0xE0FFFFFF)
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // SizedBox(
                  //   height: 110,
                  //   child: ListView(
                  //     scrollDirection: Axis.horizontal,
                  //     children: [
                  //       for (final item in AppAssets.serviceCategories.take(4))
                  //         Padding(
                  //           padding: const EdgeInsets.only(right: 10),
                  //           child: SizedBox(
                  //             width: 120,
                  //             child: ServiceImageCard(
                  //               title: item.title,
                  //               imageAsset: item.image,
                  //               height: 110,
                  //             ),
                  //           ),
                  //         ),
                  //     ],
                  //   ),
                  // ),
                  const SizedBox(height: 22),
                  PremiumCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.loginTitle,
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Login to manage your business',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: Validators.phone,
                          decoration: InputDecoration(
                            labelText: 'Mobile Number',
                            prefixText: '+91 ',
                            hintText: kDebugMode
                                ? AppConstants.demoPartnerPhone
                                : '10-digit mobile number',
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 18),
                        AppButton(
                          label: 'Send OTP',
                          isLoading: auth.isLoading,
                          onPressed: _login,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.register),
                      child: Text(
                        'New partner? Register here',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.secondaryLight,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
