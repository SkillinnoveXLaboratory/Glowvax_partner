import '../models/partner_service_model.dart';

abstract class ServiceRepository {
  Future<List<PartnerServiceModel>> getServices({bool forceRefresh = false});
  Future<PartnerServiceModel> addService(PartnerServiceModel service);
  Future<PartnerServiceModel> updateService(String id, {String? name, double? price, int? durationMinutes, bool? isActive});
  Future<void> toggleService(String id, bool isActive);
  Future<void> deleteService(String id);
}
