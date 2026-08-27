import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/partner_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/premium_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _kycLabel(KycStatus s) {
    switch (s) {
      case KycStatus.pending:
        return 'Pending';
      case KycStatus.submitted:
        return 'Under Review';
      case KycStatus.verified:
        return 'Verified';
      case KycStatus.rejected:
        return 'Rejected';
    }
  }

  Color _kycColor(KycStatus s) {
    switch (s) {
      case KycStatus.verified:
        return AppColors.success;
      case KycStatus.rejected:
        return AppColors.error;
      case KycStatus.submitted:
        return AppColors.info;
      case KycStatus.pending:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final partner = auth.partner;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profile)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 230,
              decoration: const BoxDecoration(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    AppAssets.partnerHero,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: AppColors.ink,
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.secondary.withValues(alpha: 0.35),
                          const Color(0xE218091F),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white,
                          child: Text(
                            (partner?.businessName ?? 'P')[0],
                            style: AppTextStyles.displayLarge.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          partner?.businessName ?? '',
                          style: AppTextStyles.headlineLarge.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          partner?.ownerName ?? '',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 8),
                        StatusChip(
                          label:
                              'KYC: ${_kycLabel(partner?.kycStatus ?? KycStatus.pending)}',
                          color: _kycColor(
                            partner?.kycStatus ?? KycStatus.pending,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _Tile(Icons.business, 'Business', partner?.businessName ?? ''),
            _Tile(Icons.category, 'Category', partner?.category ?? ''),
            _Tile(Icons.location_city, 'City', partner?.city ?? ''),
            _Tile(Icons.phone, 'Phone', '+91 ${partner?.phone ?? ''}'),
            _Tile(Icons.email, 'Email', partner?.email ?? ''),
            _Tile(Icons.star, 'Rating', '${partner?.rating ?? 0}'),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.edit, color: AppColors.primary),
              title: Text(
                'Edit Profile',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
              onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
            ),
            ListTile(
              leading: const Icon(Icons.schedule, color: AppColors.primary),
              title: Text(
                'Availability',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
              onTap: () => Navigator.pushNamed(context, AppRoutes.availability),
            ),
            ListTile(
              leading: const Icon(Icons.reviews, color: AppColors.primary),
              title: Text(
                'Reviews',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
              onTap: () => Navigator.pushNamed(context, AppRoutes.reviews),
            ),
            ListTile(
              leading: const Icon(Icons.verified_user, color: AppColors.primary),
              title: Text(
                'KYC Verification',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
              onTap: () => Navigator.pushNamed(context, AppRoutes.kyc),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline, color: AppColors.primary),
              title: Text(
                'Help & Support',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              onTap: () {},
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppButton(
                label: 'Logout',
                isOutlined: true,
                onPressed: () async {
                  await auth.logout();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.splash,
                      (_) => false,
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Tile(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        label,
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      subtitle: Text(
        value,
        style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}
