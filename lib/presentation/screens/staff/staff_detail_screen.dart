import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/partner_extras_model.dart';
import '../../../data/models/staff_model.dart';
import '../../providers/staff_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/premium_card.dart';
import 'staff_schedule_edit_screen.dart';

class StaffDetailScreen extends StatefulWidget {
  final String staffId;
  const StaffDetailScreen({super.key, required this.staffId});

  @override
  State<StaffDetailScreen> createState() => _StaffDetailScreenState();
}

class _StaffDetailScreenState extends State<StaffDetailScreen> {
  StaffModel? _staff;
  List<AvailabilitySlotModel> _schedule = [];
  List<LeaveModel> _leaves = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final provider = context.read<StaffProvider>();
    final results = await Future.wait([
      provider.getStaffById(widget.staffId),
      provider.getSchedule(widget.staffId),
      provider.getLeaves(widget.staffId),
    ]);
    if (mounted) {
      setState(() {
        _staff = results[0] as StaffModel?;
        _schedule = results[1] as List<AvailabilitySlotModel>;
        _leaves = results[2] as List<LeaveModel>;
        _loading = false;
      });
    }
  }

  Future<void> _applyLeave() async {
    final reasonCtrl = TextEditingController();
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Apply Leave'),
        content: TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<StaffProvider>().applyLeave(widget.staffId, date, reasonCtrl.text);
    await _load();
  }

  Future<void> _editSchedule() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => StaffScheduleEditScreen(
          staffId: widget.staffId,
          initialSchedule: _schedule,
        ),
      ),
    );
    if (updated == true) await _load();
  }

  Future<void> _deleteStaff() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Staff'),
        content: const Text('Are you sure you want to remove this staff member?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<StaffProvider>().deleteStaff(widget.staffId);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = _staff;
    return Scaffold(
      appBar: AppBar(title: Text(s?.name ?? 'Staff')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : s == null
              ? const Center(child: Text('Staff not found'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    PremiumCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name, style: AppTextStyles.headlineMedium),
                          Text(s.phone, style: AppTextStyles.bodyMedium),
                          Text('${s.role} • ${s.skills.join(', ')}', style: AppTextStyles.bodySmall),
                          const SizedBox(height: 12),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Active'),
                            value: s.status == StaffStatus.active,
                            activeThumbColor: AppColors.primary,
                            onChanged: (v) async {
                              await context.read<StaffProvider>().toggleStatus(s.id, v ? StaffStatus.active : StaffStatus.inactive);
                              await _load();
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Schedule', style: AppTextStyles.headlineMedium),
                        TextButton.icon(
                          onPressed: _editSchedule,
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_schedule.isEmpty)
                      const Text('No schedule set')
                    else
                      ..._schedule.map((slot) => ListTile(
                            title: Text(slot.day.toUpperCase()),
                            subtitle: Text('${slot.startTime} – ${slot.endTime}'),
                            trailing: Icon(slot.isAvailable ? Icons.check_circle : Icons.cancel, color: slot.isAvailable ? AppColors.success : AppColors.error),
                          )),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Leaves', style: AppTextStyles.headlineMedium),
                        TextButton(onPressed: _applyLeave, child: const Text('Apply Leave')),
                      ],
                    ),
                    if (_leaves.isEmpty)
                      const Text('No leaves')
                    else
                      ..._leaves.map((l) => ListTile(
                            title: Text(Formatters.date(l.date)),
                            subtitle: Text(l.reason),
                            trailing: Text(l.status),
                          )),
                    const SizedBox(height: 24),
                    AppButton(label: 'Remove Staff', isOutlined: true, onPressed: _deleteStaff),
                  ],
                ),
    );
  }
}
