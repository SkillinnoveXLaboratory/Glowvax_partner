import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/earning_model.dart';
import '../../../data/models/tip_record_model.dart';
import '../../providers/earning_provider.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});
  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<EarningProvider>().loadEarnings();
    });
  }

  Color _typeColor(EarningType t) {
    switch (t) {
      case EarningType.booking:
        return AppColors.success;
      case EarningType.tip:
        return AppColors.info;
      case EarningType.bonus:
        return AppColors.warning;
      case EarningType.payout:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EarningProvider>();
    final hasTips = provider.tips.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.earnings),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => provider.loadEarnings(force: true),
          ),
        ],
      ),
      body: provider.isLoading && !provider.hasLoaded
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => provider.loadEarnings(force: true),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.all(AppConstants.defaultPadding),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(
                          AppConstants.cardRadius,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Available Balance',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.currency(provider.balance),
                            style: AppTextStyles.displayLarge.copyWith(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (provider.balance > 0)
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white54),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () async {
                                  final ok = await provider.requestPayout();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          ok
                                              ? 'Payout request submitted'
                                              : 'Payout request failed',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: const Text('Request Payout'),
                              ),
                            ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _MiniStat(
                                  'Bookings Earning',
                                  Formatters.currency(provider.totalBookings),
                                ),
                              ),
                              Expanded(
                                child: _MiniStat(
                                  'Tips Received',
                                  Formatters.currency(provider.totalTips),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Transactions',
                            style: AppTextStyles.headlineMedium,
                          ),
                          if (provider.earnings.isNotEmpty)
                            Text(
                              '${provider.earnings.length} items',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: _TipsPanel(
                        tips: provider.tips,
                        totalTips: provider.totalTips,
                        isLoading: provider.isLoading && !provider.hasLoaded,
                        onRefresh: () => provider.loadEarnings(force: true),
                      ),
                    ),
                  ),
                  if (provider.earnings.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.receipt_long_outlined,
                                size: 36,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No Transactions Yet',
                              style: AppTextStyles.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              hasTips
                                  ? 'Tip history is available above. Booking transactions will appear here once completed payouts and earnings sync in.'
                                  : 'Your completed appointment earnings and customer tips will appear here in real time.',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  provider.loadEarnings(force: true),
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Refresh'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, i) {
                        final e = provider.earnings[i];
                        final isCredit = e.amount > 0;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _typeColor(
                              e.type,
                            ).withValues(alpha: 0.15),
                            child: Icon(
                              isCredit
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: _typeColor(e.type),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            e.title,
                            style: AppTextStyles.titleMedium,
                          ),
                          subtitle: Text(
                            '${e.description} • ${Formatters.date(e.createdAt)}',
                            style: AppTextStyles.bodySmall,
                          ),
                          trailing: Text(
                            '${isCredit ? '+' : ''}${Formatters.currency(e.amount)}',
                            style: AppTextStyles.titleLarge.copyWith(
                              color: isCredit
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                          ),
                        );
                      }, childCount: provider.earnings.length),
                    ),
                ],
              ),
            ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _TipsPanel extends StatelessWidget {
  const _TipsPanel({
    required this.tips,
    required this.totalTips,
    required this.isLoading,
    required this.onRefresh,
  });

  final List<TipRecordModel> tips;
  final double totalTips;
  final bool isLoading;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Customer Tips', style: AppTextStyles.headlineMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${tips.length} record${tips.length == 1 ? '' : 's'}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  Formatters.currency(totalTips),
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.textOnGold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (tips.isEmpty)
            Column(
              children: [
                Text('No tip records yet.', style: AppTextStyles.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Customer tips will appear here after successful payments.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Refresh tips'),
                ),
              ],
            )
          else
            Column(
              children: tips
                  .map((tip) => _TipTile(tip: tip))
                  .toList(growable: false),
            ),
        ],
      ),
    );
  }
}

class _TipTile extends StatelessWidget {
  const _TipTile({required this.tip});

  final TipRecordModel tip;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tip.description, style: AppTextStyles.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Txn ID: ${tip.transactionId}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  Formatters.dateTime(tip.createdAt),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '+${Formatters.currency(tip.amount)}',
            style: AppTextStyles.titleLarge.copyWith(color: AppColors.success),
          ),
        ],
      ),
    );
  }
}
