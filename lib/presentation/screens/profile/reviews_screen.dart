import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../providers/review_provider.dart';
import '../../widgets/common/premium_card.dart';
import '../../widgets/common/app_button.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<ReviewProvider>().loadReviews());
  }

  Future<void> _replyToReview(String reviewId) async {
    final textCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reply to Review'),
        content: TextField(
          controller: textCtrl,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Your reply',
            hintText: 'Thank the customer for their feedback...',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Send')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final text = textCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a reply'), backgroundColor: AppColors.warning),
      );
      return;
    }
    final success = await context.read<ReviewProvider>().replyToReview(reviewId, text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Reply sent' : 'Failed to send reply'),
        backgroundColor: success ? AppColors.success : AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReviewProvider>();
    final summary = provider.summary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Reviews'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => provider.loadReviews(force: true)),
        ],
      ),
      body: provider.isLoading && !provider.hasLoaded
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : provider.error != null && provider.reviews.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                        const SizedBox(height: 12),
                        Text(provider.error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        AppButton(label: 'Retry', onPressed: provider.loadReviews),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: provider.loadReviews,
                  color: AppColors.primary,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (summary != null)
                        PremiumCard(
                          child: Row(
                            children: [
                              Column(
                                children: [
                                  Text(
                                    summary.averageRating.toStringAsFixed(1),
                                    style: AppTextStyles.displayLarge.copyWith(color: AppColors.primary),
                                  ),
                                  const Icon(Icons.star, color: AppColors.primary),
                                ],
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${summary.totalReviews} reviews', style: AppTextStyles.titleLarge),
                                    ...List.generate(5, (i) {
                                      final star = '${5 - i}';
                                      final count = summary.distribution[star] ?? 0;
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 2),
                                        child: Row(
                                          children: [
                                            Text('$star★', style: AppTextStyles.bodySmall),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: LinearProgressIndicator(
                                                value: summary.totalReviews > 0
                                                    ? count / summary.totalReviews
                                                    : 0,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text('$count', style: AppTextStyles.bodySmall),
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      if (provider.reviews.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Text('No reviews yet — completed bookings will show feedback here'),
                          ),
                        )
                      else
                        ...provider.reviews.map(
                          (r) => PremiumCard(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: Text(r.userName, style: AppTextStyles.titleLarge)),
                                    Row(
                                      children: List.generate(
                                        r.rating,
                                        (_) => const Icon(Icons.star, size: 16, color: AppColors.primary),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(Formatters.date(r.createdAt), style: AppTextStyles.bodySmall),
                                if (r.comment.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(r.comment, style: AppTextStyles.bodyMedium),
                                ],
                                if (r.replyText != null && r.replyText!.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Your reply', style: AppTextStyles.titleMedium),
                                        const SizedBox(height: 4),
                                        Text(r.replyText!, style: AppTextStyles.bodyMedium),
                                        if (r.replyAt != null)
                                          Text(
                                            Formatters.date(r.replyAt!),
                                            style: AppTextStyles.bodySmall,
                                          ),
                                      ],
                                    ),
                                  ),
                                ] else ...[
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: () => _replyToReview(r.id),
                                      icon: const Icon(Icons.reply_outlined, size: 18),
                                      label: const Text('Reply'),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
