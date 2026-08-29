import 'package:flutter/foundation.dart';
import '../../core/network/api_exception.dart';
import '../../data/models/earning_model.dart';
import '../../data/models/tip_record_model.dart';
import '../../data/repositories/earning_repository.dart';
import '../../data/repositories/partner_repository.dart';

class EarningProvider extends ChangeNotifier {
  final EarningRepository _repo;
  final PartnerRepository _partnerRepo;
  EarningProvider(this._repo, this._partnerRepo);

  List<EarningModel> _earnings = [];
  List<TipRecordModel> _tips = [];
  double _balance = 0;
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

  List<EarningModel> get earnings => _earnings;
  List<TipRecordModel> get tips => _tips;
  double get balance => _balance;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  double get totalTips {
    if (_tips.isNotEmpty) {
      return _tips.fold(0.0, (sum, tip) => sum + tip.amount);
    }
    return _earnings
        .where((e) => e.type == EarningType.tip)
        .fold(0.0, (s, e) => s + e.amount);
  }

  double get totalBookings => _earnings
      .where((e) => e.type == EarningType.booking)
      .fold(0.0, (s, e) => s + e.amount);

  Future<void> loadEarnings({bool force = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !force) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _earnings = await _repo.getEarnings(forceRefresh: force);
      _balance = await _repo.getTotalBalance(forceRefresh: force);
      _tips = await _partnerRepo.getTips();
    } catch (e) {
      _error = safeErrorMessage(e);
      _earnings = [];
      _tips = [];
      _balance = 0;
    } finally {
      _isLoading = false;
      _hasLoaded = true;
      notifyListeners();
    }
  }

  Future<bool> requestPayout() async {
    final ok = await _repo.requestPayout();
    if (ok) await loadEarnings(force: true);
    return ok;
  }
}
