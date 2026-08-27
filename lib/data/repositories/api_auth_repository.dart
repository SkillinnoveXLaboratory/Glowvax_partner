import '../../core/logging/app_logger.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';
import '../mappers/api_mappers.dart';
import '../models/kyc_submission_model.dart';
import '../models/partner_model.dart';
import '../models/send_otp_result.dart';
import 'auth_repository.dart';

class ApiAuthRepository implements AuthRepository {
  final ApiClient _client;
  final TokenStorage _tokenStorage;

  PartnerModel? _partner;

  ApiAuthRepository({
    required ApiClient client,
    required TokenStorage tokenStorage,
  }) : _client = client,
       _tokenStorage = tokenStorage;

  @override
  String? get partnerId => _partner?.id;

  @override
  Future<SendOtpResult> sendOtp(String phone) async {
    AppLogger.state('AuthRepository', 'sendOtp', data: {'phone': phone});
    final response = await _client.post(
      ApiConstants.sendOtp,
      body: {'phone': phone},
    );
    await _tokenStorage.savePhone(phone);
    final data = response['data'] as Map<String, dynamic>?;
    final otp = data?['otp']?.toString();
    if (otp != null) AppLogger.info('Dev OTP received from API', tag: 'Auth');
    return SendOtpResult(success: response['success'] == true, otp: otp);
  }

  bool _isStaffRole(String? role) =>
      role == 'super_admin' || role == 'admin' || role == 'staff';

  ApiException get _needsRegistrationError => const ApiException(
    'Partner profile not found. Please complete registration.',
    code: 'NEEDS_REGISTRATION',
  );

  @override
  Future<PartnerModel> verifyOtp(String phone, String otp) async {
    AppLogger.state('AuthRepository', 'verifyOtp', data: {'phone': phone});
    final response = await _client.post(
      ApiConstants.verifyOtp,
      body: {'phone': phone, 'otp': otp},
    );
    final data = response['data'] as Map<String, dynamic>?;
    if (data == null) throw ApiException('Invalid verify response');

    await _tokenStorage.saveTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
    await _tokenStorage.savePhone(phone);

    final userJson = data['user'] as Map<String, dynamic>?;
    final role = userJson?['role']?.toString();

    // Staff/admin accounts cannot use the partner app.
    if (_isStaffRole(role)) {
      await _tokenStorage.clear();
      throw ApiException('This number is not registered as a partner');
    }

    try {
      final partnerId = _extractPartnerId(data);
      if (partnerId != null && partnerId.isNotEmpty) {
        _partner = await fetchPartner(partnerId);
      } else if (role == null || role == 'partner') {
        _partner = await _resolvePartnerFromProfile(phone, verifyData: data);
      } else {
        // Authenticated user/customer with no partner profile yet.
        AppLogger.info(
          'OTP verified for role "$role"; partner registration required',
          tag: 'Auth',
        );
        throw _needsRegistrationError;
      }
    } on ApiException catch (e) {
      if (e.code == 'NEEDS_REGISTRATION') rethrow;
      if (e.message.contains('not registered') ||
          e.message.contains('not found')) {
        throw _needsRegistrationError;
      }
      rethrow;
    }

    if (_partner == null || _partner!.id.isEmpty || _partner!.id == 'pending') {
      throw _needsRegistrationError;
    }

    await _cachePartner(_partner!);
    AppLogger.success(
      'Partner logged in: ${_partner?.businessName} (id: ${_partner?.id})',
    );
    return _partner!;
  }

  Future<void> _cachePartner(PartnerModel partner) async {
    await _tokenStorage.savePartnerId(partner.id);
    await _tokenStorage.savePartnerCache({
      'id': partner.id,
      'businessName': partner.businessName,
      'ownerName': partner.ownerName,
      'phone': partner.phone,
      'email': partner.email,
      'category': partner.category,
      'city': partner.city,
      'kycStatus': partner.kycStatus.name,
      'rating': partner.rating,
      'totalBookings': partner.totalBookings,
    });
  }

  PartnerModel _partnerFromCache(Map<String, dynamic> json) {
    final kyc = json['kycStatus']?.toString() ?? 'pending';
    return PartnerModel(
      id: json['id']?.toString() ?? '',
      businessName: json['businessName']?.toString() ?? '',
      ownerName: json['ownerName']?.toString() ?? 'Partner',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Wellness',
      city: json['city']?.toString() ?? '',
      kycStatus: KycStatus.values.firstWhere(
        (s) => s.name == kyc,
        orElse: () => KycStatus.pending,
      ),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      totalBookings: (json['totalBookings'] as num?)?.toInt() ?? 0,
    );
  }

  bool _isAuthError(Object e) =>
      e is ApiException && (e.statusCode == 401 || e.statusCode == 403);

  bool _isRateLimitError(Object e) => e is ApiException && e.statusCode == 429;

  String? _referenceId(dynamic value) {
    if (value is Map) {
      return value['_id']?.toString() ?? value['id']?.toString();
    }
    return value?.toString();
  }

  String? _extractPartnerId(Map<String, dynamic> data) {
    final direct = data['partnerId']?.toString();
    if (direct != null && direct.isNotEmpty) return direct;

    final partner = data['partner'];
    if (partner is Map<String, dynamic>) {
      return partner['_id']?.toString() ?? partner['id']?.toString();
    }

    final user = data['user'];
    if (user is Map<String, dynamic>) {
      final fromUser = user['partnerId']?.toString();
      if (fromUser != null && fromUser.isNotEmpty) return fromUser;
    }
    return null;
  }

  Future<PartnerModel> _resolvePartnerFromProfile(
    String phone, {
    Map<String, dynamic>? verifyData,
  }) async {
    try {
      final response = await _client.get(ApiConstants.usersMe, auth: true);
      final user = response['data'] as Map<String, dynamic>?;
      if (user != null) {
        final role = user['role']?.toString();
        if (_isStaffRole(role)) {
          throw ApiException('This number is not registered as a partner');
        }

        final partnerId = user['partnerId']?.toString();
        if (partnerId != null && partnerId.isNotEmpty) {
          return await fetchPartner(partnerId);
        }

        final userId = user['_id']?.toString() ?? user['id']?.toString();
        final found = await _findPartnerByUserOrPhone(
          userId: userId,
          phone: phone,
        );
        if (found != null) return found;

        if (role != null && role != 'partner') {
          throw _needsRegistrationError;
        }
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      AppLogger.warning('Could not resolve partner from profile: $e');
    }

    final fromVerify = verifyData != null
        ? _extractPartnerId(verifyData)
        : null;
    if (fromVerify != null) return await fetchPartner(fromVerify);

    throw _needsRegistrationError;
  }

  Future<PartnerModel?> _findPartnerByUserOrPhone({
    String? userId,
    required String phone,
  }) async {
    try {
      final response = await _client.get(
        ApiConstants.partners,
        queryParams: {'q': phone},
        auth: true,
      );
      final list = response['data'];
      if (list is! List) return null;

      for (final item in list) {
        final map = Map<String, dynamic>.from(item as Map);
        final matchesPhone = map['phone']?.toString() == phone;
        final matchesUser =
            userId != null && _referenceId(map['userId']) == userId;
        if (!matchesPhone && !matchesUser) continue;

        final partner = ApiMappers.partnerFromJson(map);
        _partner = partner;
        await _tokenStorage.savePartnerId(partner.id);
        AppLogger.success('Partner resolved via search: ${partner.id}');
        return partner;
      }
    } catch (e) {
      AppLogger.warning('Partner search failed: $e');
    }
    return null;
  }

  @override
  Future<PartnerModel> register(PartnerModel partner) async {
    AppLogger.state(
      'AuthRepository',
      'register',
      data: {'business': partner.businessName},
    );
    if (!await _tokenStorage.hasToken()) {
      throw ApiException(
        'Please verify your phone with OTP before registering.',
        code: 'NEEDS_OTP',
      );
    }
    final response = await _client.post(
      ApiConstants.partnersRegister,
      body: {
        'businessName': partner.businessName,
        'phone': partner.phone,
        if (partner.email.isNotEmpty) 'email': partner.email,
        if (partner.ownerName.isNotEmpty) 'description': partner.ownerName,
        if (partner.category.isNotEmpty) 'category': partner.category,
        'address': {
          'line1': partner.ownerName.isNotEmpty
              ? partner.ownerName
              : partner.businessName,
          'city': partner.city.isNotEmpty ? partner.city : 'Mumbai',
          'state': 'MH',
          'pincode': '400001',
        },
      },
      auth: true,
    );
    final data = response['data'] as Map<String, dynamic>?;
    if (data == null) throw ApiException('Registration failed');
    _partner = ApiMappers.partnerFromJson(data);
    await _cachePartner(_partner!);
    await _tokenStorage.savePhone(partner.phone);
    AppLogger.success(
      'Partner registered: ${_partner?.businessName} (id: ${_partner?.id})',
    );
    return _partner!;
  }

  @override
  Future<void> logout() async {
    AppLogger.state('AuthRepository', 'logout');
    try {
      if (await _tokenStorage.hasToken()) {
        await _client.post(ApiConstants.logout, auth: true);
      }
    } catch (e) {
      AppLogger.warning('Logout API failed: $e');
    } finally {
      await _tokenStorage.clear();
      await _client.clearCache();
      _partner = null;
    }
  }

  @override
  Future<PartnerModel?> getCurrentPartner() async => _partner;

  @override
  Future<PartnerModel> fetchPartner(String partnerId) async {
    AppLogger.state('AuthRepository', 'fetchPartner', data: {'id': partnerId});
    final response = await _client.get(
      '${ApiConstants.partners}/$partnerId',
      auth: true,
    );
    final data = response['data'] as Map<String, dynamic>?;
    if (data == null) throw ApiException('Partner not found');
    _partner = ApiMappers.partnerFromJson(data);
    await _tokenStorage.savePartnerId(_partner!.id);
    await _cachePartner(_partner!);
    return _partner!;
  }

  @override
  Future<PartnerModel> updatePartner(PartnerModel partner) async {
    AppLogger.state('AuthRepository', 'updatePartner');
    final response = await _client.put(
      '${ApiConstants.partners}/${partner.id}',
      body: {
        'businessName': partner.businessName,
        if (partner.email.isNotEmpty) 'email': partner.email,
        'description': partner.ownerName,
      },
      auth: true,
    );
    final data = response['data'] as Map<String, dynamic>?;
    _partner = data != null ? ApiMappers.partnerFromJson(data) : partner;
    return _partner!;
  }

  @override
  Future<KycSubmissionModel> fetchKyc(String partnerId) async {
    AppLogger.state('AuthRepository', 'fetchKyc', data: {'id': partnerId});
    try {
      final response = await _client.get(
        ApiConstants.partnerKyc(partnerId),
        auth: true,
        forceRefresh: true,
      );
      return _mapKycSubmission(response['data']);
    } on ApiException catch (e) {
      if (e.statusCode == 404) {
        return KycSubmissionModel.empty();
      }
      rethrow;
    }
  }

  @override
  Future<KycSubmissionModel> submitKyc(
    PartnerModel partner, {
    String? panNumber,
    String? gstNumber,
    Map<KycDocumentType, String>? documentPaths,
  }) async {
    AppLogger.state('AuthRepository', 'submitKyc');
    final response = await _client.postMultipart(
      ApiConstants.partnerKyc(partner.id),
      fields: {
        if (panNumber != null && panNumber.isNotEmpty) 'panNumber': panNumber,
        if (gstNumber != null && gstNumber.isNotEmpty) 'gstNumber': gstNumber,
      },
      files: {
        for (final entry in (documentPaths ?? {}).entries)
          entry.key.apiFieldName: entry.value,
      },
      auth: true,
    );

    final parsedSubmission = _mapKycSubmission(response['data']);
    final submission = parsedSubmission.copyWith(
      status: KycStatus.submitted,
      panNumber: panNumber ?? '',
      gstNumber: gstNumber ?? '',
      documents: _mergeUploadedDocuments(
        parsedSubmission.documents,
        documentPaths,
      ),
    );

    _partner = partner.copyWith(kycStatus: submission.status);
    await _cachePartner(_partner!);
    return submission;
  }

  @override
  Future<bool> restoreSession() async {
    if (!await _tokenStorage.hasSession()) {
      AppLogger.info('No saved session', tag: 'Auth');
      return false;
    }

    final cached = await _tokenStorage.getPartnerCache();
    if (cached != null) {
      _partner = _partnerFromCache(cached);
      if (_partner!.id.isNotEmpty) {
        await _tokenStorage.savePartnerId(_partner!.id);
        try {
          await fetchPartner(_partner!.id);
        } on ApiException catch (e) {
          if (e.statusCode == 404) {
            final phone = await _tokenStorage.getPhone() ?? _partner!.phone;
            if (phone.isEmpty) {
              await _tokenStorage.clear();
              _partner = null;
              return false;
            }
            try {
              _partner = await _resolvePartnerFromProfile(phone);
              await _cachePartner(_partner!);
            } catch (_) {
              await _tokenStorage.clear();
              _partner = null;
              return false;
            }
          } else {
            AppLogger.warning(
              'Cached partner validation unavailable; using local profile',
            );
          }
        }
      }
      AppLogger.success('Session restored from cache');
      return true;
    }

    try {
      final partnerId = await _tokenStorage.getPartnerId();
      if (partnerId != null && partnerId.isNotEmpty) {
        try {
          await fetchPartner(partnerId);
          AppLogger.success('Session restored for partner $partnerId');
          return true;
        } catch (e) {
          if (_isAuthError(e)) rethrow;
          if (_isRateLimitError(e)) {
            AppLogger.warning('fetchPartner rate limited, using token only');
            return await _tokenStorage.hasToken();
          }
          AppLogger.warning('fetchPartner failed: $e');
        }
      }

      final phone = await _tokenStorage.getPhone();
      if (phone != null) {
        try {
          _partner = await _resolvePartnerFromProfile(phone);
          await _cachePartner(_partner!);
          return true;
        } catch (e) {
          if (_isAuthError(e)) rethrow;
          if (_isRateLimitError(e)) {
            AppLogger.warning('resolvePartner rate limited, using token only');
            return await _tokenStorage.hasToken();
          }
          AppLogger.warning('resolvePartner failed: $e');
        }
      }

      return await _tokenStorage.hasToken();
    } catch (e) {
      if (_isAuthError(e)) {
        AppLogger.warning('Session expired, clearing tokens');
        await _tokenStorage.clear();
        _partner = null;
        return false;
      }
      AppLogger.warning('Session restore failed: $e');
      return await _tokenStorage.hasToken();
    }
  }

  Map<KycDocumentType, KycDocumentInfo> _mergeUploadedDocuments(
    Map<KycDocumentType, KycDocumentInfo> existing,
    Map<KycDocumentType, String>? selectedPaths,
  ) {
    final merged = Map<KycDocumentType, KycDocumentInfo>.from(existing);
    for (final entry in (selectedPaths ?? {}).entries) {
      final fileName = entry.value.split(RegExp(r'[\\/]')).last;
      merged[entry.key] = KycDocumentInfo(
        type: entry.key,
        fileName: fileName,
        uploaded: true,
      );
    }
    return merged;
  }

  KycSubmissionModel _mapKycSubmission(dynamic rawData) {
    final data = rawData is Map<String, dynamic>
        ? rawData
        : rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : <String, dynamic>{};
    final root = data['kyc'] is Map<String, dynamic>
        ? data['kyc'] as Map<String, dynamic>
        : data['kyc'] is Map
        ? Map<String, dynamic>.from(data['kyc'] as Map)
        : data;
    final documentsSource = root['documents'] is Map<String, dynamic>
        ? root['documents'] as Map<String, dynamic>
        : root['documents'] is Map
        ? Map<String, dynamic>.from(root['documents'] as Map)
        : root;

    return KycSubmissionModel(
      status: _mapKycStatus(
        root['status']?.toString() ?? root['kycStatus']?.toString(),
      ),
      rejectionReason:
          root['rejectionReason']?.toString() ??
          root['rejectReason']?.toString() ??
          root['reason']?.toString() ??
          root['adminRemark']?.toString(),
      panNumber:
          root['panNumber']?.toString() ?? data['panNumber']?.toString() ?? '',
      gstNumber:
          root['gstNumber']?.toString() ?? data['gstNumber']?.toString() ?? '',
      documents: {
        for (final type in KycDocumentType.values)
          type: _parseDocumentInfo(type, documentsSource, root),
      },
    );
  }

  KycStatus _mapKycStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
      case 'verified':
        return KycStatus.verified;
      case 'submitted':
      case 'under_review':
      case 'in_review':
      case 'pending':
        return KycStatus.submitted;
      case 'rejected':
        return KycStatus.rejected;
      case 'not_submitted':
      case 'draft':
      default:
        return KycStatus.pending;
    }
  }

  KycDocumentInfo _parseDocumentInfo(
    KycDocumentType type,
    Map<String, dynamic> documentsSource,
    Map<String, dynamic> root,
  ) {
    final candidate = _firstValue(documentsSource, _docKeys(type)) ??
        _firstValue(root, _docKeys(type));
    if (candidate is String && candidate.isNotEmpty) {
      return KycDocumentInfo(
        type: type,
        url: candidate,
        fileName: candidate.split('/').last,
        uploaded: true,
      );
    }
    if (candidate is bool) {
      return KycDocumentInfo(type: type, uploaded: candidate);
    }
    if (candidate is Map) {
      final map = Map<String, dynamic>.from(candidate);
      final url =
          map['url']?.toString() ??
          map['fileUrl']?.toString() ??
          map['secure_url']?.toString() ??
          map['path']?.toString();
      final fileName =
          map['fileName']?.toString() ??
          map['name']?.toString() ??
          url?.split('/').last;
      final uploaded =
          map['uploaded'] == true ||
          map['isUploaded'] == true ||
          (url != null && url.isNotEmpty);
      return KycDocumentInfo(
        type: type,
        url: url,
        fileName: fileName,
        uploaded: uploaded,
      );
    }
    return KycDocumentInfo(type: type, uploaded: false);
  }

  dynamic _firstValue(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      if (map.containsKey(key) && map[key] != null) return map[key];
    }
    return null;
  }

  List<String> _docKeys(KycDocumentType type) {
    switch (type) {
      case KycDocumentType.aadhaar:
        return ['aadhaarCard', 'aadhaar', 'aadharCard', 'aadhar'];
      case KycDocumentType.pan:
        return ['panCard', 'pan'];
      case KycDocumentType.businessLicense:
        return ['businessLicense', 'tradeLicense', 'shopLicense', 'license'];
      case KycDocumentType.bankProof:
        return ['bankProof', 'bankAccountProof', 'cancelledCheque', 'bankDocument'];
    }
  }
}
