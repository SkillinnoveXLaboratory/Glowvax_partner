import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';
import '../mappers/api_mappers.dart';
import '../models/review_model.dart';
import 'review_repository.dart';

class ApiReviewRepository implements ReviewRepository {
  final ApiClient _client;
  final TokenStorage _tokenStorage;

  ApiReviewRepository({required ApiClient client, required TokenStorage tokenStorage})
      : _client = client,
        _tokenStorage = tokenStorage;

  Future<String> _partnerId() async {
    final id = await _tokenStorage.getPartnerId();
    if (id == null || id.isEmpty) throw ApiException('Partner ID not set');
    return id;
  }

  @override
  Future<List<ReviewModel>> getReviews({bool forceRefresh = false}) async {
    final partnerId = await _partnerId();
    final response = await _client.get(
      ApiConstants.partnerReviews(partnerId),
      auth: true,
      forceRefresh: forceRefresh,
    );
    return ApiMappers.parseList(response['data'], ApiMappers.reviewFromJson);
  }

  @override
  Future<ReviewSummaryModel> getSummary({bool forceRefresh = false}) async {
    final partnerId = await _partnerId();
    final response = await _client.get(
      ApiConstants.partnerReviewSummary(partnerId),
      auth: true,
      forceRefresh: forceRefresh,
    );
    final data = response['data'] as Map<String, dynamic>? ?? {};
    final dist = data['distribution'] as Map<String, dynamic>? ?? {};
    return ReviewSummaryModel(
      averageRating: (data['averageRating'] as num?)?.toDouble() ?? 0,
      totalReviews: (data['totalReviews'] as num?)?.toInt() ?? 0,
      distribution: dist.map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }

  @override
  Future<ReviewModel> replyToReview(String reviewId, {required String text}) async {
    final response = await _client.post(
      ApiConstants.reviewReply(reviewId),
      body: {'text': text},
      auth: true,
    );
    if (response['success'] != true) {
      throw ApiException(response['message']?.toString() ?? 'Failed to reply');
    }
    final data = response['data'];
    if (data is Map<String, dynamic>) {
      return ApiMappers.reviewFromJson(data);
    }
    throw ApiException('Invalid reply response');
  }
}
