import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/staff_model.dart';
import '../../providers/staff_provider.dart';
import '../../providers/service_provider.dart';
import '../../widgets/common/premium_card.dart';
import '../../../core/utils/app_icons.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});
  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Color _staffColor(StaffStatus s) {
    switch (s) {
      case StaffStatus.active:
        return AppColors.success;
      case StaffStatus.inactive:
        return AppColors.textHint;
      case StaffStatus.onLeave:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final staffProvider = context.watch<StaffProvider>();
    final serviceProvider = context.watch<ServiceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff & Services'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          tabs: const [
            Tab(text: AppStrings.staff),
            Tab(text: AppStrings.services),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              if (_tabController.index == 0) {
                Navigator.pushNamed(
                  context,
                  AppRoutes.addStaff,
                ).then((_) => staffProvider.loadStaff(force: true));
              } else {
                Navigator.pushNamed(
                  context,
                  AppRoutes.addService,
                ).then((_) => serviceProvider.loadServices(force: true));
              }
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          staffProvider.isLoading && !staffProvider.hasLoaded
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : staffProvider.error != null && staffProvider.staff.isEmpty
              ? _LoadError(
                  message: staffProvider.error!,
                  onRetry: () => staffProvider.loadStaff(force: true),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: staffProvider.staff.length,
                  itemBuilder: (context, i) {
                    final s = staffProvider.staff[i];
                    return PremiumCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.staffDetail,
                        arguments: s.id,
                      ).then((_) => staffProvider.loadStaff(force: true)),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.12,
                            ),
                            child: Text(
                              s.name[0],
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.name,
                                  style: AppTextStyles.titleLarge,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${s.role} • ${s.completedJobs} jobs',
                                        style: AppTextStyles.bodySmall,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Icon(
                                      AppIcons.rating,
                                      size: 14,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      '${s.rating}',
                                      style: AppTextStyles.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusChip(
                            label: s.status.name,
                            color: _staffColor(s.status),
                          ),
                        ],
                      ),
                    );
                  },
                ),
          serviceProvider.isLoading && !serviceProvider.hasLoaded
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : serviceProvider.error != null &&
                    serviceProvider.services.isEmpty
              ? _LoadError(
                  message: serviceProvider.error!,
                  onRetry: () => serviceProvider.loadServices(force: true),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: serviceProvider.services.length,
                  itemBuilder: (context, i) {
                    final s = serviceProvider.services[i];
                    return PremiumCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () =>
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.serviceDetail,
                                    arguments: s.id,
                                  ).then(
                                    (_) => serviceProvider.loadServices(
                                      force: true,
                                    ),
                                  ),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.name,
                                      style: AppTextStyles.titleLarge,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${s.category} • ₹${s.price.toInt()} • ${s.durationMinutes} min',
                                      style: AppTextStyles.bodySmall,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        StatusChip(
                                          label: s.isActive
                                              ? 'Active'
                                              : 'Inactive',
                                          color: s.isActive
                                              ? AppColors.success
                                              : AppColors.textHint,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Tap for details & slots',
                                          style: AppTextStyles.bodySmall
                                              .copyWith(
                                                color: AppColors.primary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            children: [
                              Switch(
                                value: s.isActive,
                                activeThumbColor: AppColors.primary,
                                onChanged: (v) async {
                                  if (!v) {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text(
                                          'Deactivate service?',
                                        ),
                                        content: Text(
                                          '"${s.name}" will be hidden from customers. You can add it again later if needed.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, false),
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: const Text(
                                              'Deactivate',
                                              style: TextStyle(
                                                color: AppColors.error,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm != true || !context.mounted) {
                                      return;
                                    }
                                  }
                                  await serviceProvider.toggleService(s.id, v);
                                },
                              ),
                              Text(
                                s.isActive ? 'On' : 'Off',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: s.isActive
                                      ? AppColors.success
                                      : AppColors.textHint,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ],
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
            OutlinedButton(onPressed: onRetry, child: const Text('Try Again')),
          ],
        ),
      ),
    );
  }
}
