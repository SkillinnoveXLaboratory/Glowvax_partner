import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/common/brand_wordmark.dart';
import '../../widgets/common/premium_card.dart';
import '../../widgets/common/premium_background.dart';
import '../../widgets/common/service_image_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _pendingCount(DashboardProvider dashboard, BookingProvider bookings) {
    if (bookings.hasLoaded) return bookings.pendingCount;
    return dashboard.stats?.pendingBookings ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final partner = context.watch<AuthProvider>().partner;
    final dashboard = context.watch<DashboardProvider>();
    final bookings = context.watch<BookingProvider>();
    final stats = dashboard.stats;
    final hPad = Responsive.horizontalPadding(context);
    final pending = _pendingCount(dashboard, bookings);
    final today = DateTime.now();
    final todayBookings = bookings.bookings
        .where((b) =>
            b.scheduledAt.year == today.year &&
            b.scheduledAt.month == today.month &&
            b.scheduledAt.day == today.day)
        .toList();

    return PremiumBackground(
      strongPurple: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: RefreshIndicator(
            color: AppColors.secondary,
            backgroundColor: AppColors.surface,
            onRefresh: () async {
              if (!mounted) return;
              await Future.wait([
                context.read<DashboardProvider>().loadStats(force: true),
                context.read<BookingProvider>().loadBookings(force: true),
              ]);
            },
            child: Stack(
              children: [
                CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 0),
                        child: const BrandLockup(
                          markSize: 40,
                          wordmarkSize: 24,
                          showPartner: true,
                        ),
                      ),
                    ),

                    // Studio Header Banner
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 8),
                        child: WebImageBanner(
                          imageAsset: AppAssets.background,
                          kicker: partner?.category ?? 'Partner Studio',
                          title: partner?.businessName ?? 'Studio Dashboard',
                          subtitle: partner?.city.isNotEmpty == true
                              ? '${partner!.city} • Live Partner Studio'
                              : 'Manage bookings, staff, and earnings in one place.',
                          height: 200,
                          trailing: Row(
                            children: [
                              _MiniStat(
                                '${stats?.avgRating ?? 0.0}',
                                'Rating',
                              ),
                              const SizedBox(width: 10),
                              _MiniStat(
                                '${partner?.totalBookings ?? stats?.todayBookings ?? 0}',
                                'Bookings',
                              ),
                              const SizedBox(width: 10),
                              _MiniStat(
                                '${stats?.activeStaff ?? 0}',
                                'Staff',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Quick Operations Action Bar
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: _QuickActionButton(
                                icon: Icons.person_add_alt_1_rounded,
                                label: 'Add Staff',
                                onTap: () => Navigator.pushNamed(context, AppRoutes.addStaff),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _QuickActionButton(
                                icon: Icons.design_services_rounded,
                                label: 'Add Service',
                                onTap: () => Navigator.pushNamed(context, AppRoutes.addService),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _QuickActionButton(
                                icon: Icons.schedule_rounded,
                                label: 'Hours',
                                onTap: () => Navigator.pushNamed(context, AppRoutes.availability),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _QuickActionButton(
                                icon: Icons.star_outline_rounded,
                                label: 'Reviews',
                                onTap: () => Navigator.pushNamed(context, AppRoutes.reviews),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Overview Stats
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(hPad, 18, hPad, 10),
                        child: Text(
                          "Today's Overview",
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      sliver: SliverGrid(
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              Responsive.gridCrossAxisCount(context),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio:
                              Responsive.gridAspectRatio(context),
                        ),
                        delegate: SliverChildListDelegate([
                          StatCard(
                            title: 'Today Earnings',
                            value: Formatters.currency(
                              stats?.todayEarnings ?? 0,
                            ),
                            icon: Icons.trending_up_rounded,
                            color: AppColors.secondary,
                          ),
                          StatCard(
                            title: 'Pending Requests',
                            value: '$pending',
                            icon: Icons.pending_actions_rounded,
                            color: AppColors.warning,
                          ),
                          StatCard(
                            title: 'Today Appointments',
                            value: '${stats?.todayBookings ?? todayBookings.length}',
                            icon: Icons.event_rounded,
                            color: AppColors.primary,
                          ),
                          StatCard(
                            title: 'Week Earnings',
                            value: Formatters.currency(
                              stats?.weekEarnings ?? 0,
                            ),
                            icon: Icons.account_balance_wallet_rounded,
                            color: AppColors.secondaryLight,
                          ),
                        ]),
                      ),
                    ),

                    // Attention banner if pending bookings exist
                    if (pending > 0)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 8),
                          child: PremiumCard(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.secondary.withValues(alpha: 0.25),
                                AppColors.primary.withValues(alpha: 0.12),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.notifications_active_rounded,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$pending bookings need attention',
                                        style: AppTextStyles.titleLarge,
                                      ),
                                      Text(
                                        'Open Bookings tab to confirm requests',
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // Customer Reviews Quick Tile
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 14),
                        child: PremiumCard(
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.reviews,
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: AppColors.purpleGradient,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.reviews_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Customer Reviews',
                                      style: AppTextStyles.titleLarge,
                                    ),
                                    Text(
                                      'View client feedback and ratings',
                                      style: AppTextStyles.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 16,
                                color: AppColors.secondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 110)),
                  ],
                ),
                if (dashboard.isLoading)
                  const Positioned(
                    top: 8,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String label;
  const _MiniStat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 10,
              color: const Color(0xCCFFFFFF),
            ),
          ),
        ],
      ),
    );
  }
}
