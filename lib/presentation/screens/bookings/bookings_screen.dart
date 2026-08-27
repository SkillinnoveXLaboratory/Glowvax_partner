import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/partner_booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/premium_card.dart';
import '../../widgets/common/premium_background.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});
  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  static const _filters = [
    _FilterTab(
      keyName: 'all',
      label: 'All',
      icon: Icons.grid_view_rounded,
    ),
    _FilterTab(
      keyName: 'pending',
      label: 'Pending',
      icon: Icons.hourglass_top_rounded,
    ),
    _FilterTab(
      keyName: 'active',
      label: 'Active',
      icon: Icons.play_circle_outline_rounded,
    ),
    _FilterTab(
      keyName: 'completed',
      label: 'Done',
      icon: Icons.check_circle_outline_rounded,
    ),
  ];

  Color _statusColor(PartnerBookingStatus s) {
    switch (s) {
      case PartnerBookingStatus.pending:
        return AppColors.warning;
      case PartnerBookingStatus.accepted:
        return AppColors.info;
      case PartnerBookingStatus.inProgress:
        return AppColors.primary;
      case PartnerBookingStatus.completed:
        return AppColors.success;
      case PartnerBookingStatus.cancelled:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();

    return PremiumBackground(
      strongPurple: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(AppStrings.bookings),
          backgroundColor: Colors.transparent,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: _BookingFilterBar(
                filters: _filters,
                selected: provider.filter,
                countFor: provider.countForFilter,
                onSelected: provider.setFilter,
              ),
            ),
            Expanded(
              child: provider.isLoading && !provider.hasLoaded
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.secondary,
                      ),
                    )
                  : provider.error != null && provider.bookings.isEmpty
                      ? _LoadError(
                          message: provider.error!,
                          onRetry: () => provider.loadBookings(force: true),
                        )
                      : provider.bookings.isEmpty
                          ? Center(
                              child: Text(
                                'No bookings found',
                                style: AppTextStyles.bodyMedium,
                              ),
                            )
                          : RefreshIndicator(
                              color: AppColors.secondary,
                              onRefresh: () =>
                                  provider.loadBookings(force: true),
                              child: ListView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                itemCount: provider.bookings.length,
                                itemBuilder: (context, index) {
                                  final b = provider.bookings[index];
                                  return PremiumCard(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(16),
                                    onTap: () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.bookingDetail,
                                      arguments: b.id,
                                    ).then(
                                      (_) =>
                                          provider.loadBookings(force: true),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                b.serviceName,
                                                style: AppTextStyles.titleLarge,
                                              ),
                                            ),
                                            StatusChip(
                                              label: b.status.label,
                                              color: _statusColor(b.status),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          b.packageName,
                                          style: AppTextStyles.bodyMedium,
                                        ),
                                        const Divider(height: 20),
                                        _Row(Icons.person, b.customerName),
                                        _Row(Icons.phone, b.customerPhone),
                                        _Row(
                                          Icons.schedule,
                                          Formatters.dateTime(b.scheduledAt),
                                        ),
                                        _Row(Icons.location_on, b.address),
                                        _Row(
                                          Icons.payments,
                                          Formatters.currency(b.amount),
                                        ),
                                        _Row(
                                          Icons.account_balance_wallet,
                                          '${b.paymentMethodLabel} • ${b.paymentStatusLabel}',
                                        ),
                                        if (b.assignedStaffName != null)
                                          _Row(
                                            Icons.badge,
                                            b.assignedStaffName!,
                                          ),
                                        const SizedBox(height: 12),
                                        if (b.status ==
                                            PartnerBookingStatus.pending)
                                          Row(
                                            children: [
                                              Expanded(
                                                child: AppButton(
                                                  label: 'Accept',
                                                  onPressed: () => provider
                                                      .acceptBooking(b.id),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: AppButton(
                                                  label: 'Reject',
                                                  isOutlined: true,
                                                  onPressed: () => provider
                                                      .rejectBooking(b.id),
                                                ),
                                              ),
                                            ],
                                          ),
                                        if (b.status ==
                                            PartnerBookingStatus.accepted)
                                          AppButton(
                                            label: 'Start Service',
                                            onPressed: () =>
                                                provider.startBooking(b.id),
                                          ),
                                        if (b.status ==
                                            PartnerBookingStatus.inProgress)
                                          AppButton(
                                            label: 'Mark Complete',
                                            onPressed: () =>
                                                provider.completeBooking(b.id),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTab {
  final String keyName;
  final String label;
  final IconData icon;
  const _FilterTab({
    required this.keyName,
    required this.label,
    required this.icon,
  });
}

class _BookingFilterBar extends StatelessWidget {
  final List<_FilterTab> filters;
  final String selected;
  final int Function(String) countFor;
  final ValueChanged<String> onSelected;

  const _BookingFilterBar({
    required this.filters,
    required this.selected,
    required this.countFor,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                colors: [Color(0x22B46CFF), Color(0x14D6A23D)],
              )
            : null,
        color: isDark ? null : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? const Color(0x28FFFFFF) : const Color(0x1A000000),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        children: [
          for (final f in filters)
            Expanded(
              child: _BookingFilterPill(
                label: f.label,
                icon: f.icon,
                count: countFor(f.keyName),
                selected: selected == f.keyName,
                onTap: () => onSelected(f.keyName),
              ),
            ),
        ],
      ),
    );
  }
}

class _BookingFilterPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _BookingFilterPill({
    required this.label,
    required this.icon,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: selected
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFD6A23D), Color(0xFFB46CFF)],
                    )
                  : null,
              color: selected ? null : Colors.transparent,
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.secondary.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? AppColors.ink : AppColors.textMuted,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: selected ? AppColors.ink : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.black.withValues(alpha: 0.18)
                        : AppColors.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: GoogleFonts.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: selected ? AppColors.ink : AppColors.secondary,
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

class _LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, color: AppColors.error, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            AppButton(label: 'Try Again', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Row(this.icon, this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),
        ],
      ),
    );
  }
}
