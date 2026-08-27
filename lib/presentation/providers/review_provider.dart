import 'package:flutter/foundation.dart';
import '../../core/network/api_exception.dart';
import '../../data/models/review_model.dart';
import '../../data/repositories/review_repository.dart';

class ReviewProvider extends ChangeNotifier {
  final ReviewRepository _repo;
  ReviewProvider(this._repo);

  List<ReviewModel> _reviews = [];
  ReviewSummaryModel? _summary;
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

  List<ReviewModel> get reviews => _reviews;
  ReviewSummaryModel? get summary => _summary;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  Future<void> loadReviews({bool force = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !force) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _reviews = await _repo.getReviews(forceRefresh: force);
      _summary = await _repo.getSummary(forceRefresh: force);
    } catch (e) {
      _error = safeErrorMessage(e);
    } finally {
      _isLoading = false;
      _hasLoaded = true;
      notifyListeners();
    }
  }

  Future<bool> replyToReview(String reviewId, String text) async {
    try {
      final updated = await _repo.replyToReview(reviewId, text: text);
      final index = _reviews.indexWhere((r) => r.id == reviewId);
      if (index >= 0) {
        _reviews[index] = updated;
      }
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = safeErrorMessage(e);
      notifyListeners();
      return false;
    }
  }
}
