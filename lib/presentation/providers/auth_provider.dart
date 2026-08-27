import 'package:flutter/foundation.dart';
import '../../core/network/api_exception.dart';
import '../../data/models/kyc_submission_model.dart';
import '../../data/models/partner_model.dart';
import '../../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo;
  AuthProvider(this._repo);

  PartnerModel? _partner;
  KycSubmissionModel? _kycSubmission;
  PartnerModel? _pendingRegistration;
  bool _isLoading = false;
  bool _isKycLoading = false;
  String? _error;
  String? _pendingPhone;
  String? _devOtp;
  bool _postRegistrationFlow = false;
  bool _needsPartnerRegistration = false;
  bool _otpVerifiedPendingRegistration = false;

  PartnerModel? get partner => _partner;
  KycSubmissionModel? get kycSubmission => _kycSubmission;
  PartnerModel? get pendingRegistration => _pendingRegistration;
  bool get isLoading => _isLoading;
  bool get isKycLoading => _isKycLoading;
  String? get error => _error;
  String? get pendingPhone => _pendingPhone;
  String? get devOtp => _devOtp;
  bool get isLoggedIn => _partner != null;
  bool get postRegistrationFlow => _postRegistrationFlow;
  bool get needsPartnerRegistration => _needsPartnerRegistration;
  bool get otpVerifiedPendingRegistration => _otpVerifiedPendingRegistration;
  bool get needsKycCompletion {
    final status = _kycSubmission?.status ?? _partner?.kycStatus;
    return status == KycStatus.pending || status == KycStatus.rejected;
  }

  String _parseError(Object e) => safeErrorMessage(e);

  Future<bool> sendOtp(String phone) async {
    _isLoading = true;
    _error = null;
    _pendingPhone = phone;
    notifyListeners();
    try {
      final result = await _repo.sendOtp(phone);
      _devOtp = kDebugMode ? result.otp : null;
      return result.success;
    } catch (e) {
      _error = _parseError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOtp(String otp) async {
    if (_pendingPhone == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _partner = await _repo.verifyOtp(_pendingPhone!, otp);
      _needsPartnerRegistration = false;
      _otpVerifiedPendingRegistration = false;

      // Register form was filled before OTP — complete partner profile now.
      if (_pendingRegistration != null) {
        _partner = await _repo.register(_pendingRegistration!);
        _pendingRegistration = null;
        _postRegistrationFlow = true;
      }
      return true;
    } on ApiException catch (e) {
      if (e.code == 'NEEDS_REGISTRATION') {
        _otpVerifiedPendingRegistration = true;
        if (_pendingRegistration != null) {
          try {
            _partner = await _repo.register(_pendingRegistration!);
            _pendingRegistration = null;
            _needsPartnerRegistration = false;
            _otpVerifiedPendingRegistration = false;
            _postRegistrationFlow = true;
            return true;
          } catch (regErr) {
            _needsPartnerRegistration = true;
            _error = _parseError(regErr);
            return false;
          }
        }
        _needsPartnerRegistration = true;
        return true;
      }
      _error = _parseError(e);
      return false;
    } catch (e) {
      _error = _parseError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Start registration: stash business details, send OTP, then verify.
  Future<bool> startRegistration(PartnerModel partner) async {
    _isLoading = true;
    _error = null;
    _pendingRegistration = partner;
    _pendingPhone = partner.phone;
    _postRegistrationFlow = true;
    notifyListeners();
    try {
      final otpResult = await _repo.sendOtp(partner.phone);
      _devOtp = kDebugMode ? otpResult.otp : null;
      return otpResult.success;
    } catch (e) {
      _error = _parseError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Complete partner profile after OTP (authenticated).
  Future<bool> submitPartnerProfile(PartnerModel partner) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _partner = await _repo.register(partner);
      _pendingPhone = partner.phone;
      _pendingRegistration = null;
      _needsPartnerRegistration = false;
      _otpVerifiedPendingRegistration = false;
      _postRegistrationFlow = true;
      return true;
    } catch (e) {
      _error = _parseError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @Deprecated('Use startRegistration or submitPartnerProfile')
  Future<bool> register(PartnerModel partner) => startRegistration(partner);

  Future<bool> restoreSession() async {
    _isLoading = true;
    notifyListeners();
    try {
      final ok = await _repo.restoreSession();
      if (ok) {
        _partner = await _repo.getCurrentPartner();
        if (_partner != null) {
          await _loadKycStatusSilently(_partner!.id);
        }
      } else {
        _partner = null;
        _kycSubmission = null;
      }
      return ok && _partner != null;
    } catch (e) {
      _error = _parseError(e);
      _partner = null;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitKyc(
    PartnerModel partner, {
    String? panNumber,
    String? gstNumber,
    Map<KycDocumentType, String>? documentPaths,
  }) async {
    _isKycLoading = true;
    _error = null;
    notifyListeners();
    try {
      _kycSubmission = await _repo.submitKyc(
        partner,
        panNumber: panNumber,
        gstNumber: gstNumber,
        documentPaths: documentPaths,
      );
      _partner = partner.copyWith(kycStatus: _kycSubmission!.status);
      _postRegistrationFlow = false;
      return true;
    } catch (e) {
      _error = _parseError(e);
      return false;
    } finally {
      _isKycLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadKycStatus() async {
    final partner = _partner;
    if (partner == null) return;
    _isKycLoading = true;
    _error = null;
    notifyListeners();
    try {
      _kycSubmission = await _repo.fetchKyc(partner.id);
      _partner = partner.copyWith(kycStatus: _kycSubmission!.status);
    } catch (e) {
      _error = _parseError(e);
    } finally {
      _isKycLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadKycStatusSilently(String partnerId) async {
    try {
      _kycSubmission = await _repo.fetchKyc(partnerId);
      if (_partner != null) {
        _partner = _partner!.copyWith(kycStatus: _kycSubmission!.status);
      }
    } catch (_) {
      // Keep session restore resilient even if KYC details are unavailable.
    }
  }

  Future<void> updateProfile(PartnerModel partner) async {
    _partner = await _repo.updatePartner(partner);
    notifyListeners();
  }

  Future<void> logout() async {
    await _repo.logout();
    _partner = null;
    _pendingPhone = null;
    _pendingRegistration = null;
    _devOtp = null;
    _kycSubmission = null;
    _postRegistrationFlow = false;
    _needsPartnerRegistration = false;
    _otpVerifiedPendingRegistration = false;
    notifyListeners();
  }

  void setPendingPhone(String phone) => _pendingPhone = phone;
}
