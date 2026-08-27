import '../../core/logging/app_logger.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';
import '../mappers/api_mappers.dart';
import '../models/earning_model.dart';
import 'earning_repository.dart';

class ApiEarningRepository implements EarningRepository {
  final ApiClient _client;
  final TokenStorage _tokenStorage;

  ApiEarningRepository({required ApiClient client, required TokenStorage tokenStorage})
      : _client = client,
        _tokenStorage = tokenStorage;

  Future<String> _partnerId() async {
    final id = await _tokenStorage.getPartnerId();
    if (id == null || id.isEmpty) throw ApiException('Partner ID not set');
    return id;
  }

  @override
  Future<List<EarningModel>> getEarnings({bool forceRefresh = false}) async {
    AppLogger.state('EarningRepository', 'getEarnings');
    final partnerId = await _partnerId();
    final response = await _client.get(
      ApiConstants.partnerEarningTransactions(partnerId),
      auth: true,
      forceRefresh: forceRefresh,
    );
    return ApiMappers.parseList(response['data'], ApiMappers.earningFromJson);
  }

  @override
  Future<double> getTotalBalance({bool forceRefresh = false}) async {
    AppLogger.state('EarningRepository', 'getTotalBalance');
    final partnerId = await _partnerId();

    try {
      final response = await _client.get(
        ApiConstants.partnerEarnings(partnerId),
        auth: true,
        forceRefresh: forceRefresh,
      );
      final data = response['data'] as Map<String, dynamic>?;
      final balance = (data?['walletBalance'] as num?)?.toDouble();
      if (balance != null) return balance;
    } catch (e) {
      AppLogger.warning('Partner earnings balance failed: $e');
    }

    try {
      final response = await _client.get(
        ApiConstants.partnerWallet(partnerId),
        auth: true,
        forceRefresh: forceRefresh,
      );
      final data = response['data'] as Map<String, dynamic>?;
      return (data?['walletBalance'] as num?)?.toDouble() ?? 0;
    } catch (e) {
      AppLogger.warning('Wallet balance unavailable: $e');
      return 0;
    }
  }

  @override
  Future<bool> requestPayout() async {
    AppLogger.state('EarningRepository', 'requestPayout');
    try {
      final partnerId = await _partnerId();
      await _client.post(ApiConstants.partnerPayout(partnerId), auth: true);
      return true;
    } catch (e) {
      AppLogger.warning('Payout failed: $e');
      return false;
    }
  }
}
