import 'package:flutter/foundation.dart';
import '../../core/network/api_exception.dart';
import '../../data/models/earning_model.dart';
import '../../data/repositories/booking_repository.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardRepository _repo;
  DashboardProvider(this._repo);

  DashboardStatsModel? _stats;
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

  DashboardStatsModel? get stats => _stats;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  Future<void> loadStats({bool force = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !force) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _stats = await _repo.getStats(forceRefresh: force);
    } catch (e) {
      _error = safeErrorMessage(e);
    } finally {
      _isLoading = false;
      _hasLoaded = true;
      notifyListeners();
    }
  }
}
