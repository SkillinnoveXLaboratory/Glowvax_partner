import '../../core/logging/app_logger.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';
import '../mappers/api_mappers.dart';
import '../models/earning_model.dart';
import '../models/partner_booking_model.dart';
import 'booking_repository.dart';

class ApiBookingRepository implements BookingRepository {
  final ApiClient _client;
  final TokenStorage _tokenStorage;

  ApiBookingRepository({required ApiClient client, required TokenStorage tokenStorage})
      : _client = client,
        _tokenStorage = tokenStorage;

  Future<String> _partnerId() async {
    final id = await _tokenStorage.getPartnerId();
    if (id == null || id.isEmpty) throw ApiException('Partner ID not set');
    return id;
  }

  @override
  Future<List<PartnerBookingModel>> getBookings({bool forceRefresh = false}) async {
    AppLogger.state('BookingRepository', 'getBookings');
    final partnerId = await _partnerId();
    final response = await _client.get(
      ApiConstants.partnerBookings(partnerId),
      auth: true,
      forceRefresh: forceRefresh,
    );
    return ApiMappers.parseList(response['data'], ApiMappers.bookingFromJson);
  }

  @override
  Future<List<PartnerBookingModel>> getPendingBookings() async {
    final all = await getBookings();
    return all.where((b) => b.status == PartnerBookingStatus.pending).toList();
  }

  @override
  Future<PartnerBookingModel?> getBookingById(String id) async {
    final response = await _client.get(ApiConstants.booking(id), auth: true);
    final data = response['data'] as Map<String, dynamic>?;
    return data != null ? ApiMappers.bookingFromJson(data) : null;
  }

  @override
  Future<void> updateBookingStatus(String id, PartnerBookingStatus status) async {
    AppLogger.state('BookingRepository', 'updateBookingStatus', data: {'id': id, 'status': status.name});
    final path = switch (status) {
      PartnerBookingStatus.accepted => ApiConstants.bookingConfirm(id),
      PartnerBookingStatus.inProgress => ApiConstants.bookingStart(id),
      PartnerBookingStatus.completed => ApiConstants.bookingComplete(id),
      PartnerBookingStatus.cancelled => ApiConstants.bookingReject(id),
      PartnerBookingStatus.pending => ApiConstants.booking(id),
    };
    if (status == PartnerBookingStatus.cancelled) {
      await _client.put(path, body: {'reason': 'Rejected by partner'}, auth: true);
    } else if (status != PartnerBookingStatus.pending) {
      await _client.put(path, auth: true);
    }
  }

  @override
  Future<void> assignStaff(String bookingId, String staffId, String staffName) async {
    AppLogger.state('BookingRepository', 'assignStaff', data: {'bookingId': bookingId, 'staffId': staffId});
    final partnerId = await _partnerId();
    await _client.post(
      ApiConstants.staffAssign(partnerId, staffId),
      body: {'staffId': staffId, 'bookingId': bookingId},
      auth: true,
    );
  }
}

class ApiDashboardRepository implements DashboardRepository {
  final ApiClient _client;
  final TokenStorage _tokenStorage;

  ApiDashboardRepository({
    required ApiClient client,
    required TokenStorage tokenStorage,
  })  : _client = client,
        _tokenStorage = tokenStorage;

  @override
  Future<DashboardStatsModel> getStats({bool forceRefresh = false}) async {
    AppLogger.state('DashboardRepository', 'getStats');
    var partnerId = await _tokenStorage.getPartnerId();
    if (partnerId == null || partnerId.isEmpty) {
      final cache = await _tokenStorage.getPartnerCache();
      partnerId = cache?['id']?.toString();
      if (partnerId != null && partnerId.isNotEmpty) {
        await _tokenStorage.savePartnerId(partnerId);
      }
    }
    if (partnerId == null || partnerId.isEmpty) throw ApiException('Partner ID not set');

    final response = await _client.get(
      ApiConstants.partnerAnalytics(partnerId),
      auth: true,
      forceRefresh: forceRefresh,
    );
    final analytics = response['data'] as Map<String, dynamic>? ?? {};

    return ApiMappers.dashboardFromAnalytics(analytics);
  }
}
