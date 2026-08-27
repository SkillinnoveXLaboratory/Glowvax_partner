import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/partner_extras_model.dart';
import '../../providers/partner_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/premium_card.dart';

class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<PartnerProvider>().loadAvailability());
  }

  String _dayLabel(String day) {
    const labels = {'mon': 'Monday', 'tue': 'Tuesday', 'wed': 'Wednesday', 'thu': 'Thursday', 'fri': 'Friday', 'sat': 'Saturday', 'sun': 'Sunday'};
    return labels[day] ?? day;
  }

  Future<void> _blockSlot() async {
    final startCtrl = TextEditingController(text: '10:00');
    final endCtrl = TextEditingController(text: '12:00');
    DateTime date = DateTime.now().add(const Duration(days: 1));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Block Time Slot'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Date'),
              subtitle: Text('${date.year}-${date.month}-${date.day}'),
              onTap: () async {
                final picked = await showDatePicker(context: ctx, initialDate: date, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 90)));
                if (picked != null) date = picked;
              },
            ),
            TextField(controller: startCtrl, decoration: const InputDecoration(labelText: 'Start (HH:mm)')),
            TextField(controller: endCtrl, decoration: const InputDecoration(labelText: 'End (HH:mm)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Block')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final success = await context.read<PartnerProvider>().blockSlot(date: date, startTime: startCtrl.text, endTime: endCtrl.text);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Slot blocked' : 'Failed to block slot')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PartnerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Availability'),
        actions: [
          IconButton(icon: const Icon(Icons.block), tooltip: 'Block slot', onPressed: _blockSlot),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.availability.length,
                    itemBuilder: (context, i) {
                      final slot = provider.availability[i];
                      return PremiumCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(_dayLabel(slot.day), style: AppTextStyles.titleLarge)),
                                Switch(
                                  value: slot.isAvailable,
                                  activeThumbColor: AppColors.primary,
                                  onChanged: (v) => provider.updateSlot(i, AvailabilitySlotModel(
                                    day: slot.day,
                                    startTime: slot.startTime,
                                    endTime: slot.endTime,
                                    isAvailable: v,
                                  )),
                                ),
                              ],
                            ),
                            if (slot.isAvailable) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(child: TextFormField(
                                    initialValue: slot.startTime,
                                    decoration: const InputDecoration(labelText: 'Start'),
                                    onChanged: (v) => provider.updateSlot(i, AvailabilitySlotModel(day: slot.day, startTime: v, endTime: slot.endTime, isAvailable: slot.isAvailable)),
                                  )),
                                  const SizedBox(width: 12),
                                  Expanded(child: TextFormField(
                                    initialValue: slot.endTime,
                                    decoration: const InputDecoration(labelText: 'End'),
                                    onChanged: (v) => provider.updateSlot(i, AvailabilitySlotModel(day: slot.day, startTime: slot.startTime, endTime: v, isAvailable: slot.isAvailable)),
                                  )),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: AppButton(
                    label: 'Save Availability',
                    isLoading: provider.isSavingAvailability,
                    onPressed: provider.isSavingAvailability
                        ? null
                        : () async {
                            final ok = await provider.saveAvailability();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? 'Booking hours saved'
                                        : (provider.error ?? 'Save failed'),
                                  ),
                                  backgroundColor: ok ? AppColors.success : AppColors.error,
                                ),
                              );
                            }
                          },
                  ),
                ),
              ],
            ),
    );
  }
}
