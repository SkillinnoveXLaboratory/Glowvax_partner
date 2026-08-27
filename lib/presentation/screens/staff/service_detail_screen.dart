import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/partner_extras_model.dart';
import '../../../data/models/partner_service_model.dart';
import '../../providers/partner_provider.dart';
import '../../providers/service_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/premium_card.dart';

class ServiceDetailScreen extends StatefulWidget {
  final String serviceId;
  const ServiceDetailScreen({super.key, required this.serviceId});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _durationController = TextEditingController();
  PartnerServiceModel? _service;
  bool _loading = true;
  bool _saving = false;
  DateTime _previewDate = DateTime.now().add(const Duration(days: 1));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final serviceProvider = context.read<ServiceProvider>();
    final partnerProvider = context.read<PartnerProvider>();
    await serviceProvider.loadServices();
    await partnerProvider.loadAvailability();
    await partnerProvider.loadBookableSlots(_previewDate);
    final service = serviceProvider.getServiceById(widget.serviceId);
    if (mounted) {
      setState(() {
        _service = service;
        _loading = false;
      });
      if (service != null) _bindService(service);
    }
  }

  void _bindService(PartnerServiceModel service) {
    _nameController.text = service.name;
    _priceController.text = service.price.toInt().toString();
    _durationController.text = service.durationMinutes.toString();
  }

  String _dayLabel(String day) {
    const labels = {
      'mon': 'Monday',
      'tue': 'Tuesday',
      'wed': 'Wednesday',
      'thu': 'Thursday',
      'fri': 'Friday',
      'sat': 'Saturday',
      'sun': 'Sunday',
    };
    return labels[day] ?? day;
  }

  String _weekdayKey(DateTime date) {
    const keys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
    return keys[date.weekday - 1];
  }

  Future<void> _saveService() async {
    if (_service == null) return;
    setState(() => _saving = true);
    try {
      await context.read<ServiceProvider>().updateServiceDetails(
        id: _service!.id,
        name: _nameController.text.trim(),
        price: double.tryParse(_priceController.text),
        durationMinutes: int.tryParse(_durationController.text),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Service updated'),
            backgroundColor: AppColors.success,
          ),
        );
        await _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              safeErrorMessage(
                e,
                fallback: 'Service update failed. Please try again.',
              ),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  DateTime _nextEnabledPreviewDate(PartnerProvider partner) {
    for (var i = 0; i < 14; i++) {
      final date = DateTime.now().add(Duration(days: i + 1));
      final dayKey = _weekdayKey(date);
      final schedule = partner.availability
          .where((a) => a.day == dayKey)
          .firstOrNull;
      if (schedule != null && schedule.isAvailable) return date;
    }
    return DateTime.now().add(const Duration(days: 1));
  }

  Future<void> _saveAvailability() async {
    final partnerProvider = context.read<PartnerProvider>();
    final ok = await partnerProvider.saveAvailability();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Booking hours saved — slots will appear for enabled days'
              : (partnerProvider.error ?? 'Failed to save booking hours'),
        ),
        backgroundColor: ok ? AppColors.success : AppColors.error,
      ),
    );
    if (ok) {
      setState(() => _previewDate = _nextEnabledPreviewDate(partnerProvider));
      await partnerProvider.loadBookableSlots(_previewDate);
    }
  }

  Future<void> _pickPreviewDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _previewDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked == null || !mounted) return;
    setState(() => _previewDate = picked);
    await context.read<PartnerProvider>().loadBookableSlots(picked);
  }

  Future<void> _blockSlot() async {
    final startCtrl = TextEditingController(text: '14:00');
    final endCtrl = TextEditingController(text: '15:00');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Block time range'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Date: ${_previewDate.year}-${_previewDate.month}-${_previewDate.day}',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: startCtrl,
              decoration: const InputDecoration(labelText: 'Start (HH:mm)'),
            ),
            TextField(
              controller: endCtrl,
              decoration: const InputDecoration(labelText: 'End (HH:mm)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Block'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final success = await context.read<PartnerProvider>().blockSlot(
      date: _previewDate,
      startTime: startCtrl.text.trim(),
      endTime: endCtrl.text.trim(),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Time blocked' : 'Failed to block time'),
          backgroundColor: success ? AppColors.success : AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final partner = context.watch<PartnerProvider>();

    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_service == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Service')),
        body: const Center(child: Text('Service not found')),
      );
    }

    final dayKey = _weekdayKey(_previewDate);
    final daySchedule = partner.availability
        .where((a) => a.day == dayKey)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(_service!.name)),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          children: [
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Service details', style: AppTextStyles.headlineMedium),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Service name',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price (₹)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Duration (minutes)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Category: ${_service!.category}',
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Save service',
                    isLoading: _saving,
                    onPressed: _saveService,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly booking hours',
                    style: AppTextStyles.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Set when customers can book. The app auto-generates time slots from these hours.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(partner.availability.length, (i) {
                    final slot = partner.availability[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _dayLabel(slot.day),
                                  style: AppTextStyles.titleMedium,
                                ),
                              ),
                              Switch(
                                value: slot.isAvailable,
                                activeThumbColor: AppColors.primary,
                                onChanged: (v) => partner.updateSlot(
                                  i,
                                  AvailabilitySlotModel(
                                    day: slot.day,
                                    startTime: slot.startTime,
                                    endTime: slot.endTime,
                                    isAvailable: v,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (slot.isAvailable)
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    initialValue: slot.startTime,
                                    decoration: const InputDecoration(
                                      labelText: 'Start',
                                      isDense: true,
                                    ),
                                    onChanged: (v) => partner.updateSlot(
                                      i,
                                      AvailabilitySlotModel(
                                        day: slot.day,
                                        startTime: v,
                                        endTime: slot.endTime,
                                        isAvailable: slot.isAvailable,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    initialValue: slot.endTime,
                                    decoration: const InputDecoration(
                                      labelText: 'End',
                                      isDense: true,
                                    ),
                                    onChanged: (v) => partner.updateSlot(
                                      i,
                                      AvailabilitySlotModel(
                                        day: slot.day,
                                        startTime: slot.startTime,
                                        endTime: v,
                                        isAvailable: slot.isAvailable,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    );
                  }),
                  AppButton(
                    label: 'Save booking hours',
                    isLoading: partner.isSavingAvailability,
                    onPressed: partner.isSavingAvailability
                        ? null
                        : _saveAvailability,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Customer-visible slots',
                          style: AppTextStyles.headlineMedium,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _pickPreviewDate,
                        icon: const Icon(Icons.calendar_today, size: 18),
                        label: Text(
                          '${_previewDate.day}/${_previewDate.month}/${_previewDate.year}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (daySchedule == null || !daySchedule.isAvailable)
                    Text(
                      'This day is off in your weekly schedule. Enable it above to show slots.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.warning,
                      ),
                    )
                  else
                    Text(
                      'Hours for ${_dayLabel(dayKey)}: ${daySchedule.startTime} – ${daySchedule.endTime}',
                      style: AppTextStyles.bodySmall,
                    ),
                  const SizedBox(height: 12),
                  if (partner.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  else if (partner.bookableSlots.isEmpty)
                    Text(
                      'No slots for this date yet. Save booking hours and pick a day that is enabled.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: partner.bookableSlots.map((slot) {
                        return Chip(
                          label: Text(slot.label),
                          backgroundColor: slot.isAvailable
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : AppColors.cardBorder,
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _blockSlot,
                    icon: const Icon(Icons.block, color: AppColors.error),
                    label: const Text('Block time on this date'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
