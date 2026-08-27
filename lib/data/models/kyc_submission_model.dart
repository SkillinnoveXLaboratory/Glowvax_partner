import 'partner_model.dart';

enum KycDocumentType { aadhaar, pan, businessLicense, bankProof }

extension KycDocumentTypeX on KycDocumentType {
  String get label {
    switch (this) {
      case KycDocumentType.aadhaar:
        return 'Aadhaar Card';
      case KycDocumentType.pan:
        return 'PAN Card';
      case KycDocumentType.businessLicense:
        return 'Business License';
      case KycDocumentType.bankProof:
        return 'Bank Account Proof';
    }
  }

  String get subtitle {
    switch (this) {
      case KycDocumentType.aadhaar:
        return 'Government ID proof';
      case KycDocumentType.pan:
        return 'Tax identification';
      case KycDocumentType.businessLicense:
        return 'Shop or trade license';
      case KycDocumentType.bankProof:
        return 'Cancelled cheque or bank statement';
    }
  }

  String get apiFieldName {
    switch (this) {
      case KycDocumentType.aadhaar:
        return 'aadhaarCard';
      case KycDocumentType.pan:
        return 'panCard';
      case KycDocumentType.businessLicense:
        return 'businessLicense';
      case KycDocumentType.bankProof:
        return 'bankProof';
    }
  }
}

class KycDocumentInfo {
  final KycDocumentType type;
  final String? url;
  final String? fileName;
  final bool uploaded;

  const KycDocumentInfo({
    required this.type,
    this.url,
    this.fileName,
    this.uploaded = false,
  });

  KycDocumentInfo copyWith({
    String? url,
    String? fileName,
    bool? uploaded,
  }) {
    return KycDocumentInfo(
      type: type,
      url: url ?? this.url,
      fileName: fileName ?? this.fileName,
      uploaded: uploaded ?? this.uploaded,
    );
  }
}

class KycSubmissionModel {
  final KycStatus status;
  final String? rejectionReason;
  final String panNumber;
  final String gstNumber;
  final Map<KycDocumentType, KycDocumentInfo> documents;

  const KycSubmissionModel({
    required this.status,
    this.rejectionReason,
    this.panNumber = '',
    this.gstNumber = '',
    this.documents = const {},
  });

  bool get canEdit =>
      status == KycStatus.pending || status == KycStatus.rejected;

  bool get isApproved => status == KycStatus.verified;

  bool get isUnderReview => status == KycStatus.submitted;

  bool get requiresResubmission => status == KycStatus.rejected;

  bool hasUploaded(KycDocumentType type) => documents[type]?.uploaded == true;

  KycSubmissionModel copyWith({
    KycStatus? status,
    String? rejectionReason,
    String? panNumber,
    String? gstNumber,
    Map<KycDocumentType, KycDocumentInfo>? documents,
  }) {
    return KycSubmissionModel(
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      panNumber: panNumber ?? this.panNumber,
      gstNumber: gstNumber ?? this.gstNumber,
      documents: documents ?? this.documents,
    );
  }

  factory KycSubmissionModel.empty() =>
      const KycSubmissionModel(status: KycStatus.pending);
}
