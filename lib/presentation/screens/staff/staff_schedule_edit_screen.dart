import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/partner_extras_model.dart';
import '../../providers/staff_provider.dart';
import '../../widgets/common/app_button.dart';

class StaffScheduleEditScreen extends StatefulWidget {
  final String staffId;
  final List<AvailabilitySlotModel> initialSchedule;

  const StaffScheduleEditScreen({
    super.key,
    required this.staffId,
    required this.initialSchedule,
  });

  @override
  State<StaffScheduleEditScreen> createState() => _StaffScheduleEditScreenState();
}

class _StaffScheduleEditScreenState extends State<StaffScheduleEditScreen> {
  static const _days = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
  static const _dayLabels = {
    'mon': 'Monday',
    'tue': 'Tuesday',
    'wed': 'Wednesday',
    'thu': 'Thursday',
    'fri': 'Friday',
    'sat': 'Saturday',
    'sun': 'Sunday',
  };

  late final Map<String, _DayEditor> _editors;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _editors = {};
    for (final day in _days) {
      final existing = widget.initialSchedule.where((s) => s.day == day).firstOrNull;
      _editors[day] = _DayEditor(
        available: existing?.isAvailable ?? false,
        start: TextEditingController(text: existing?.startTime ?? '09:00'),
        end: TextEditingController(text: existing?.endTime ?? '18:00'),
      );
    }
  }

  @override
  void dispose() {
    for (final e in _editors.values) {
      e.start.dispose();
      e.end.dispose();
    }
    super.dispose();
  }

  List<AvailabilitySlotModel> _buildSchedule() {
    return _days
        .where((day) => _editors[day]!.available)
        .map(
          (day) => AvailabilitySlotModel(
            day: day,
            startTime: _editors[day]!.start.text.trim(),
            endTime: _editors[day]!.end.text.trim(),
            isAvailable: true,
          ),
        )
        .toList();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await context.read<StaffProvider>().updateSchedule(widget.staffId, _buildSchedule());
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Schedule updated'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update schedule'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Schedule')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Set working days and hours for this staff member.', style: AppTextStyles.bodyMedium),
          const SizedBox(height: 16),
          ..._days.map((day) {
            final editor = _editors[day]!;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(_dayLabels[day] ?? day, style: AppTextStyles.titleLarge),
                      value: editor.available,
                      activeThumbColor: AppColors.primary,
                      onChanged: (v) => setState(() => editor.available = v),
                    ),
                    if (editor.available) ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: editor.start,
                              decoration: const InputDecoration(labelText: 'Start (HH:mm)'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: editor.end,
                              decoration: const InputDecoration(labelText: 'End (HH:mm)'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          AppButton(label: 'Save Schedule', isLoading: _saving, onPressed: _save),
        ],
      ),
    );
  }
}

class _DayEditor {
  bool available;
  final TextEditingController start;
  final TextEditingController end;

  _DayEditor({required this.available, required this.start, required this.end});
}
