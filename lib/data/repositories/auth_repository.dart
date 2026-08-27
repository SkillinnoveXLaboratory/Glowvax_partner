import '../models/kyc_submission_model.dart';
import '../models/partner_model.dart';
import '../models/send_otp_result.dart';

abstract class AuthRepository {
  String? get partnerId;
  Future<SendOtpResult> sendOtp(String phone);
  Future<PartnerModel> verifyOtp(String phone, String otp);
  Future<PartnerModel> register(PartnerModel partner);
  Future<void> logout();
  Future<PartnerModel?> getCurrentPartner();
  Future<PartnerModel> fetchPartner(String partnerId);
  Future<PartnerModel> updatePartner(PartnerModel partner);
  Future<KycSubmissionModel> fetchKyc(String partnerId);
  Future<KycSubmissionModel> submitKyc(
    PartnerModel partner, {
    String? panNumber,
    String? gstNumber,
    Map<KycDocumentType, String>? documentPaths,
  });
  Future<bool> restoreSession();
}
