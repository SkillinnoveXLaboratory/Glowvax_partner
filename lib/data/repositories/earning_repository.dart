import '../models/earning_model.dart';

abstract class EarningRepository {
  Future<List<EarningModel>> getEarnings({bool forceRefresh = false});
  Future<double> getTotalBalance({bool forceRefresh = false});
  Future<bool> requestPayout();
}
