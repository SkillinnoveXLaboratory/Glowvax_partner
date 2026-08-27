import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/staff_model.dart';
import '../../providers/staff_provider.dart';
import '../../widgets/common/app_button.dart';

class AddStaffScreen extends StatefulWidget {
  const AddStaffScreen({super.key});
  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _roleController = TextEditingController();
  final _skillsController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _roleController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameController.text.isEmpty || _phoneController.text.isEmpty) return;
    await context.read<StaffProvider>().addStaff(StaffModel(
      id: 'st_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      role: _roleController.text.trim().isEmpty ? 'Staff' : _roleController.text.trim(),
      skills: _skillsController.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Staff')),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Full Name')),
            const SizedBox(height: 16),
            TextField(controller: _phoneController, keyboardType: TextInputType.phone, maxLength: 10, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: 'Phone', counterText: '')),
            const SizedBox(height: 16),
            TextField(controller: _roleController, decoration: const InputDecoration(labelText: 'Role (e.g. Stylist)')),
            const SizedBox(height: 16),
            TextField(controller: _skillsController, decoration: const InputDecoration(labelText: 'Skills (comma separated)')),
            const Spacer(),
            AppButton(label: 'Add Staff', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
