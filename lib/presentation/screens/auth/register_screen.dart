import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/partner_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessController = TextEditingController();
  final _ownerController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _cityController = TextEditingController(text: 'Mumbai');
  String _category = 'Parlour';
  bool _phoneLocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final pending = auth.pendingRegistration;
      if (pending != null) {
        _businessController.text = pending.businessName;
        _ownerController.text = pending.ownerName;
        _phoneController.text = pending.phone;
        _emailController.text = pending.email;
        _cityController.text = pending.city.isNotEmpty ? pending.city : 'Mumbai';
        _category = pending.category.isNotEmpty ? pending.category : _category;
      } else if (auth.pendingPhone != null && auth.pendingPhone!.isNotEmpty) {
        _phoneController.text = auth.pendingPhone!;
      }
      if (auth.otpVerifiedPendingRegistration) {
        setState(() => _phoneLocked = true);
      }
    });
  }

  @override
  void dispose() {
    _businessController.dispose();
    _ownerController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final partner = PartnerModel(
      id: 'partner_new',
      businessName: _businessController.text.trim(),
      ownerName: _ownerController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      category: _category,
      city: _cityController.text.trim(),
    );

    // Already verified OTP via login — submit partner profile with auth token.
    if (auth.otpVerifiedPendingRegistration) {
      final ok = await auth.submitPartnerProfile(partner);
      if (!mounted) return;
      if (ok) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.kyc,
          (_) => false,
        );
      } else if (auth.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(auth.error!),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    // New registration: OTP first, then authenticated /partners/register.
    final ok = await auth.startRegistration(partner);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, AppRoutes.otp);
    } else if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final alreadyVerified = auth.otpVerifiedPendingRegistration;
    return Scaffold(
      appBar: AppBar(title: const Text('Partner Registration')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (alreadyVerified) ...[
                Text(
                  'Phone verified. Complete your business details to finish registration.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _businessController,
                decoration: const InputDecoration(labelText: 'Business Name'),
                validator: (v) =>
                    Validators.required(v, field: 'Business name'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ownerController,
                decoration: const InputDecoration(labelText: 'Owner Name'),
                validator: (v) => Validators.required(v, field: 'Owner name'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                enabled: !_phoneLocked,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Mobile',
                  prefixText: '+91 ',
                  counterText: '',
                ),
                validator: Validators.phone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ['Parlour', 'Spa', 'Tattoo', 'Parlour & Spa']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 32),
              AppButton(
                label: alreadyVerified
                    ? 'Complete Registration'
                    : 'Verify Phone & Register',
                isLoading: auth.isLoading,
                onPressed: _register,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
