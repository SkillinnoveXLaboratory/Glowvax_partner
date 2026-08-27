import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/partner_booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/staff_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/premium_card.dart';

class BookingDetailScreen extends StatefulWidget {
  final String bookingId;
  const BookingDetailScreen({super.key, required this.bookingId});

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  PartnerBookingModel? _booking;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
      context.read<StaffProvider>().loadStaff();
    });
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final booking = await context.read<BookingProvider>().getBookingById(widget.bookingId);
      if (mounted) {
        setState(() {
          _booking = booking;
        });
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Color _statusColor(PartnerBookingStatus s) {
    switch (s) {
      case PartnerBookingStatus.pending: return AppColors.warning;
      case PartnerBookingStatus.accepted: return AppColors.info;
      case PartnerBookingStatus.inProgress: return AppColors.primary;
      case PartnerBookingStatus.completed: return AppColors.success;
      case PartnerBookingStatus.cancelled: return AppColors.error;
    }
  }

  Future<void> _assignStaff() async {
    final staff = context.read<StaffProvider>().activeStaff;
    if (staff.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No active staff available')));
      return;
    }
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Assign Staff Specialist', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 4),
              Text('Select a staff member for this appointment', style: AppTextStyles.bodySmall),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: staff.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.cardBorder),
                  itemBuilder: (context, i) {
                    final s = staff[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                        child: Text(s.name.isNotEmpty ? s.name[0] : 'S', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ),
                      title: Text(s.name, style: AppTextStyles.titleMedium),
                      subtitle: Text('${s.role} • ${s.phone}', style: AppTextStyles.bodySmall),
                      trailing: const Icon(Icons.check_circle_outline_rounded, color: AppColors.primary),
                      onTap: () => Navigator.pop(ctx, s.id),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || !mounted) return;
    final name = staff.firstWhere((s) => s.id == selected).name;
    await context.read<BookingProvider>().assignStaff(widget.bookingId, selected, name);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<BookingProvider>();
    final b = _booking;

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Details')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : b == null
              ? const Center(child: Text('Booking not found'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      PremiumCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(b.serviceName, style: AppTextStyles.headlineMedium)),
                                StatusChip(label: b.status.label, color: _statusColor(b.status)),
                              ],
                            ),
                            Text(b.packageName, style: AppTextStyles.bodyMedium),
                            const Divider(height: 24),
                            _InfoRow(Icons.person, 'Customer', b.customerName),
                            _InfoRow(Icons.phone, 'Phone', b.customerPhone),
                            _InfoRow(Icons.schedule, 'Scheduled', Formatters.dateTime(b.scheduledAt)),
                            _InfoRow(Icons.location_on, 'Address', b.address),
                            _InfoRow(Icons.payments, 'Amount', Formatters.currency(b.amount)),
                            _InfoRow(Icons.account_balance_wallet, 'Payment', '${b.paymentMethodLabel} • ${b.paymentStatusLabel}'),
                            if (b.assignedStaffName != null)
                              _InfoRow(Icons.badge, 'Staff', b.assignedStaffName!),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (b.status == PartnerBookingStatus.pending) ...[
                        AppButton(label: 'Accept Booking', onPressed: () async {
                          await provider.acceptBooking(b.id);
                          await _load();
                        }),
                        const SizedBox(height: 8),
                        AppButton(label: 'Reject', isOutlined: true, onPressed: () async {
                          await provider.rejectBooking(b.id);
                          if (mounted) Navigator.pop(context);
                        }),
                      ],
                      if (b.status == PartnerBookingStatus.accepted) ...[
                        AppButton(label: 'Assign Staff', isOutlined: true, onPressed: _assignStaff),
                        const SizedBox(height: 8),
                        AppButton(label: 'Start Service', onPressed: () async {
                          await provider.startBooking(b.id);
                          await _load();
                        }),
                      ],
                      if (b.status == PartnerBookingStatus.inProgress)
                        AppButton(label: 'Mark Complete', onPressed: () async {
                          await provider.completeBooking(b.id);
                          await _load();
                        }),
                    ],
                  ),
                ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodySmall),
                Text(value, style: AppTextStyles.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
