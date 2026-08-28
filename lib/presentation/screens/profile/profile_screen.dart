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

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Device Default';
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
    }
  }

  IconData _themeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return Icons.brightness_auto;
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
    }
  }

  Future<void> _showThemeSheet(
    BuildContext context,
    ThemeProvider themeProvider,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).bottomSheetTheme.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Appearance', style: AppTextStyles.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'Choose how Glowvax Partner looks on this device.',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 16),
                for (final mode in ThemeMode.values) ...[
                  PremiumCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    onTap: () async {
                      await themeProvider.setMode(mode);
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext);
                      }
                    },
                    color: themeProvider.mode == mode
                        ? AppColors.primary.withValues(alpha: 0.10)
                        : null,
                    child: Row(
                      children: [
                        Icon(_themeIcon(mode), color: AppColors.primary),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _themeLabel(mode),
                                style: AppTextStyles.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                mode == ThemeMode.system
                                    ? 'Follow your phone settings'
                                    : mode == ThemeMode.light
                                    ? 'Always use light appearance'
                                    : 'Always use dark appearance',
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: themeProvider.mode == mode
                                ? AppColors.primary
                                : Colors.transparent,
                            border: Border.all(
                              color: themeProvider.mode == mode
                                  ? AppColors.primary
                                  : AppColors.line,
                              width: 1.6,
                            ),
                          ),
                          child: themeProvider.mode == mode
                              ? const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: AppColors.textOnGold,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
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
                    errorBuilder: (_, _, _) => const ColoredBox(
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
              leading: const Icon(Icons.palette_outlined, color: AppColors.primary),
              title: Text(
                'Appearance',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                _themeLabel(theme.mode),
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
              onTap: () => _showThemeSheet(context, theme),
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
