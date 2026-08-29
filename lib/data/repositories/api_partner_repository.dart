import '../../core/logging/app_logger.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';
import '../mappers/api_mappers.dart';
import '../models/bookable_slot_model.dart';
import '../models/partner_extras_model.dart';
import '../models/tip_record_model.dart';
import 'partner_repository.dart';

class ApiPartnerRepository implements PartnerRepository {
  final ApiClient _client;
  final TokenStorage _tokenStorage;

  ApiPartnerRepository({
    required ApiClient client,
    required TokenStorage tokenStorage,
  }) : _client = client,
       _tokenStorage = tokenStorage;

  Future<String> _partnerId() async {
    final id = await _tokenStorage.getPartnerId();
    if (id == null || id.isEmpty) throw ApiException('Partner ID not set');
    return id;
  }

  @override
  Future<List<AvailabilitySlotModel>> getAvailability() async {
    AppLogger.state('PartnerRepository', 'getAvailability');
    final partnerId = await _partnerId();
    final response = await _client.get(
      ApiConstants.partnerAvailability(partnerId),
      auth: true,
    );
    return ApiMappers.parseList(
      response['data'],
      ApiMappers.availabilityFromJson,
    );
  }

  @override
  Future<List<AvailabilitySlotModel>> updateAvailability(
    List<AvailabilitySlotModel> slots,
  ) async {
    AppLogger.state('PartnerRepository', 'updateAvailability');
    final partnerId = await _partnerId();
    final body = slots.map((s) => s.toJson()).toList();
    final response = await _client.put(
      ApiConstants.partnerAvailability(partnerId),
      body: body,
      auth: true,
    );
    return ApiMappers.parseList(
      response['data'],
      ApiMappers.availabilityFromJson,
    );
  }

  @override
  Future<List<BookableSlotModel>> getBookableSlots(DateTime date) async {
    final partnerId = await _partnerId();
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final response = await _client.get(
      ApiConstants.partnerSlots(partnerId),
      queryParams: {'date': dateStr},
      auth: true,
    );
    return ApiMappers.bookableSlotsFromApi(response['data']);
  }

  @override
  Future<void> blockSlot({
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    AppLogger.state('PartnerRepository', 'blockSlot', data: {'date': date});
    final partnerId = await _partnerId();
    await _client.put(
      ApiConstants.partnerBlockSlots(partnerId),
      body: {'date': date, 'startTime': startTime, 'endTime': endTime},
      auth: true,
    );
  }

  @override
  Future<List<String>> getGallery() async {
    final partnerId = await _partnerId();
    final response = await _client.get(
      ApiConstants.partnerGallery(partnerId),
      auth: true,
    );
    final data = response['data'];
    if (data is List) return data.map((e) => e.toString()).toList();
    return [];
  }

  @override
  Future<PartnerStatsModel> getStats() async {
    final partnerId = await _partnerId();
    final response = await _client.get(
      ApiConstants.partnerStats(partnerId),
      auth: true,
    );
    final data = response['data'] as Map<String, dynamic>? ?? {};
    return PartnerStatsModel(
      totalBookings: (data['totalBookings'] as num?)?.toInt() ?? 0,
      completedBookings: (data['completedBookings'] as num?)?.toInt() ?? 0,
      totalRevenue: (data['totalRevenue'] as num?)?.toDouble() ?? 0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  Future<List<TipRecordModel>> getTips() async {
    final partnerId = await _partnerId();
    final response = await _client.get(
      ApiConstants.partnerTips(partnerId),
      auth: true,
    );
    return ApiMappers.parseList(response['data'], ApiMappers.tipRecordFromJson);
  }
}
