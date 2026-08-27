import 'package:flutter/foundation.dart';
import '../../core/network/api_exception.dart';
import '../../data/models/partner_service_model.dart';
import '../../data/repositories/service_repository.dart';

class ServiceProvider extends ChangeNotifier {
  final ServiceRepository _repo;
  ServiceProvider(this._repo);

  List<PartnerServiceModel> _services = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

  List<PartnerServiceModel> get services => _services;
  List<PartnerServiceModel> get activeServices =>
      _services.where((s) => s.isActive).toList();
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  Future<void> loadServices({bool force = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !force) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _services = await _repo.getServices(forceRefresh: force);
    } catch (e) {
      _error = safeErrorMessage(e);
    } finally {
      _isLoading = false;
      _hasLoaded = true;
      notifyListeners();
    }
  }

  Future<void> addService(PartnerServiceModel service) async {
    await _repo.addService(service);
    await loadServices(force: true);
  }

  PartnerServiceModel? getServiceById(String id) {
    try {
      return _services.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateServiceDetails({
    required String id,
    String? name,
    double? price,
    int? durationMinutes,
    bool? isActive,
  }) async {
    await _repo.updateService(
      id,
      name: name,
      price: price,
      durationMinutes: durationMinutes,
      isActive: isActive,
    );
    await loadServices(force: true);
    return true;
  }

  Future<void> toggleService(String id, bool isActive) async {
    await _repo.toggleService(id, isActive);
    await loadServices(force: true);
  }

  Future<void> deleteService(String id) async {
    await _repo.deleteService(id);
    await loadServices(force: true);
  }
}
