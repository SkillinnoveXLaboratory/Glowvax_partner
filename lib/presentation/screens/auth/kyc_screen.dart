import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/kyc_submission_model.dart';
import '../../../data/models/partner_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/premium_card.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  final _panController = TextEditingController();
  final _gstController = TextEditingController();
  final Map<KycDocumentType, String> _selectedPaths = {};
  String? _lastHydratedSignature;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().loadKycStatus();
    });
  }

  @override
  void dispose() {
    _panController.dispose();
    _gstController.dispose();
    super.dispose();
  }

  Future<void> _pickFile(KycDocumentType type) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (!mounted || file == null) return;

    final path = file.path;
    if (path == null || path.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to read the selected file. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _selectedPaths[type] = path;
    });
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    final partner = auth.partner;
    if (partner == null) return;

    final pan = _panController.text.trim().toUpperCase();
    final gst = _gstController.text.trim().toUpperCase();
    final submission = auth.kycSubmission ?? KycSubmissionModel.empty();

    final missingDocs = KycDocumentType.values
        .where(
          (type) =>
              _selectedPaths[type] == null && !submission.hasUploaded(type),
        )
        .toList();
    final invalidSelectedFiles = _selectedPaths.values
        .where((path) => !File(path).existsSync())
        .toList();

    if (!_isValidPan(pan)) {
      _showError('Enter a valid PAN number.');
      return;
    }
    if (gst.isNotEmpty && !_isValidGst(gst)) {
      _showError('Enter a valid GST number or leave it empty.');
      return;
    }
    if (missingDocs.isNotEmpty) {
      _showError('Please upload all required KYC documents before submitting.');
      return;
    }
    if (invalidSelectedFiles.isNotEmpty) {
      _showError('One or more selected files are no longer available. Please pick them again.');
      return;
    }

    final ok = await auth.submitKyc(
      partner,
      panNumber: pan,
      gstNumber: gst,
      documentPaths: _selectedPaths,
    );
    if (!mounted) return;

    if (ok) {
      _selectedPaths.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('KYC submitted successfully and is now under review.'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (_) => false);
    } else if (auth.error != null) {
      _showError(auth.error!);
    }
  }

  Future<void> _refresh() async {
    await context.read<AuthProvider>().loadKycStatus();
  }

  void _hydrateFromSubmission(KycSubmissionModel submission) {
    final signature =
        '${submission.status.name}|${submission.panNumber}|${submission.gstNumber}|${submission.rejectionReason ?? ''}';
    if (_lastHydratedSignature == signature) return;
    _lastHydratedSignature = signature;

    if (_panController.text.trim().isEmpty && submission.panNumber.isNotEmpty) {
      _panController.text = submission.panNumber;
    }
    if (_gstController.text.trim().isEmpty && submission.gstNumber.isNotEmpty) {
      _gstController.text = submission.gstNumber;
    }
  }

  bool _isValidPan(String value) =>
      RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(value);

  bool _isValidGst(String value) =>
      RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][A-Z0-9]Z[A-Z0-9]$')
          .hasMatch(value);

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  String _statusLabel(KycStatus status) {
    switch (status) {
      case KycStatus.pending:
        return 'Pending';
      case KycStatus.submitted:
        return 'Under Review';
      case KycStatus.verified:
        return 'Approved';
      case KycStatus.rejected:
        return 'Rejected';
    }
  }

  String _statusDescription(KycStatus status) {
    switch (status) {
      case KycStatus.pending:
        return 'Upload all required documents to activate KYC review.';
      case KycStatus.submitted:
        return 'Your documents have been sent to Glowvax for verification.';
      case KycStatus.verified:
        return 'KYC is approved. Your partner profile is verified.';
      case KycStatus.rejected:
        return 'Your previous submission was rejected. Please correct and re-upload.';
    }
  }

  Color _statusColor(KycStatus status) {
    switch (status) {
      case KycStatus.pending:
        return AppColors.warning;
      case KycStatus.submitted:
        return AppColors.info;
      case KycStatus.verified:
        return AppColors.success;
      case KycStatus.rejected:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final partner = auth.partner;
    final submission = auth.kycSubmission ?? KycSubmissionModel.empty();
    _hydrateFromSubmission(submission);

    if (partner == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.kyc)),
        body: const Center(child: Text('Partner profile not available.')),
      );
    }

    final statusColor = _statusColor(submission.status);
    final isEditable = submission.canEdit;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.kyc),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: auth.isKycLoading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Complete KYC Verification',
                    style: AppTextStyles.headlineLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _statusDescription(submission.status),
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    runSpacing: 12,
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusChip(
                        label: 'Status: ${_statusLabel(submission.status)}',
                        color: statusColor,
                      ),
                      Text(
                        partner.businessName,
                        style: AppTextStyles.titleMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (submission.requiresResubmission &&
                (submission.rejectionReason ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 16),
              PremiumCard(
                color: statusColor.withValues(alpha: 0.08),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rejection Reason',
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      submission.rejectionReason!,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Documents', style: AppTextStyles.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Accepted formats: JPG, PNG, PDF',
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  for (final type in KycDocumentType.values) ...[
                    _DocUploadCard(
                      type: type,
                      info: submission.documents[type],
                      selectedPath: _selectedPaths[type],
                      enabled: isEditable,
                      onTap: isEditable ? () => _pickFile(type) : null,
                    ),
                    if (type != KycDocumentType.values.last)
                      const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Business Details', style: AppTextStyles.titleLarge),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _panController,
                    enabled: isEditable,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'PAN Number',
                      hintText: 'ABCDE1234F',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _gstController,
                    enabled: isEditable,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'GST Number (optional)',
                      hintText: '22ABCDE1234F1Z5',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (submission.isApproved)
              AppButton(
                label: 'Go To Dashboard',
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.main,
                  (_) => false,
                ),
              )
            else if (submission.isUnderReview)
              AppButton(
                label: 'KYC Under Review',
                onPressed: null,
              )
            else
              AppButton(
                label: submission.requiresResubmission
                    ? 'Re-submit KYC'
                    : 'Submit KYC',
                isLoading: auth.isKycLoading,
                onPressed: auth.isKycLoading ? null : _submit,
              ),
            const SizedBox(height: 12),
            Text(
              isEditable
                  ? 'All four documents are required before submission.'
                  : 'Pull down or tap refresh to check the latest KYC status.',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _DocUploadCard extends StatelessWidget {
  const _DocUploadCard({
    required this.type,
    required this.info,
    required this.selectedPath,
    required this.enabled,
    required this.onTap,
  });

  final KycDocumentType type;
  final KycDocumentInfo? info;
  final String? selectedPath;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasSelectedFile = selectedPath != null && selectedPath!.isNotEmpty;
    final hasServerUpload = info?.uploaded == true;
    final isUploaded = hasSelectedFile || hasServerUpload;
    final color = isUploaded ? AppColors.success : AppColors.primary;
    final fileLabel = hasSelectedFile
        ? selectedPath!.split(RegExp(r'[\\/]')).last
        : info?.fileName;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isUploaded
                  ? color.withValues(alpha: 0.45)
                  : AppColors.line,
            ),
            color: isUploaded
                ? color.withValues(alpha: 0.06)
                : AppColors.surfaceElevated.withValues(alpha: 0.45),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isUploaded ? Icons.check_circle : Icons.upload_file,
                  color: color,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(type.label, style: AppTextStyles.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      isUploaded
                          ? (fileLabel == null || fileLabel.isEmpty
                                ? 'Uploaded'
                                : fileLabel)
                          : type.subtitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: isUploaded
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: enabled ? onTap : null,
                child: Text(
                  !enabled
                      ? 'Locked'
                      : isUploaded
                      ? 'Replace'
                      : 'Upload',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
