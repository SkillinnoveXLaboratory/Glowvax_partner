import '../models/review_model.dart';

abstract class ReviewRepository {
  Future<List<ReviewModel>> getReviews({bool forceRefresh = false});
  Future<ReviewSummaryModel> getSummary({bool forceRefresh = false});
  Future<ReviewModel> replyToReview(String reviewId, {required String text});
}
