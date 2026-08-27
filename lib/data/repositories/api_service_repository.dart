import '../../core/logging/app_logger.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';
import '../mappers/api_mappers.dart';
import '../models/partner_service_model.dart';
import 'service_repository.dart';

class ApiServiceRepository implements ServiceRepository {
  final ApiClient _client;
  final TokenStorage _tokenStorage;
  String? _defaultCategoryId;

  ApiServiceRepository({required ApiClient client, required TokenStorage tokenStorage})
      : _client = client,
        _tokenStorage = tokenStorage;

  Future<String> _partnerId() async {
    final id = await _tokenStorage.getPartnerId();
    if (id == null || id.isEmpty) throw ApiException('Partner ID not set');
    return id;
  }

  Future<String> _resolveCategoryId(String categoryName) async {
    if (_defaultCategoryId != null) return _defaultCategoryId!;
    try {
      final response = await _client.get('/search/filters');
      final data = response['data'] as Map<String, dynamic>?;
      final categories = data?['categories'] as List?;
      if (categories != null && categories.isNotEmpty) {
        for (final item in categories) {
          final map = Map<String, dynamic>.from(item as Map);
          final name = map['name']?.toString().toLowerCase() ?? '';
          if (name.contains(categoryName.toLowerCase()) || categoryName.isEmpty) {
            _defaultCategoryId = map['_id']?.toString();
            if (_defaultCategoryId != null) return _defaultCategoryId!;
          }
        }
        _defaultCategoryId = (categories.first as Map)['_id']?.toString();
      }
    } catch (e) {
      AppLogger.warning('Could not load categories: $e');
    }
    return _defaultCategoryId ?? '';
  }

  @override
  Future<List<PartnerServiceModel>> getServices({bool forceRefresh = false}) async {
    AppLogger.state('ServiceRepository', 'getServices');
    final partnerId = await _partnerId();
    final response = await _client.get(
      ApiConstants.partnerServices(partnerId),
      auth: true,
      forceRefresh: forceRefresh,
    );
    return ApiMappers.parseList(response['data'], ApiMappers.serviceFromJson);
  }

  @override
  Future<PartnerServiceModel> addService(PartnerServiceModel service) async {
    AppLogger.state('ServiceRepository', 'addService', data: {'name': service.name});
    final partnerId = await _partnerId();
    final categoryId = await _resolveCategoryId(service.category);
    final response = await _client.post(
      ApiConstants.partnerServices(partnerId),
      body: {
        'name': service.name,
        if (categoryId.isNotEmpty) 'categoryId': categoryId,
        'price': service.price.round(),
        'duration': service.durationMinutes,
      },
      auth: true,
    );
    final data = response['data'] as Map<String, dynamic>?;
    return data != null ? ApiMappers.serviceFromJson(data) : service;
  }

  @override
  Future<PartnerServiceModel> updateService(String id, {String? name, double? price, int? durationMinutes, bool? isActive}) async {
    final partnerId = await _partnerId();
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (price != null) body['price'] = price.round();
    if (durationMinutes != null) body['duration'] = durationMinutes;
    if (isActive != null) body['isActive'] = isActive;
    final response = await _client.put(ApiConstants.partnerService(partnerId, id), body: body, auth: true);
    final data = response['data'] as Map<String, dynamic>?;
    if (data == null) throw ApiException('Update failed');
    return ApiMappers.serviceFromJson(data);
  }

  @override
  Future<void> toggleService(String id, bool isActive) async {
    await updateService(id, isActive: isActive);
  }

  @override
  Future<void> deleteService(String id) async {
    AppLogger.state('ServiceRepository', 'deleteService', data: {'id': id});
    final partnerId = await _partnerId();
    await _client.delete(ApiConstants.partnerService(partnerId, id), auth: true);
  }
}
