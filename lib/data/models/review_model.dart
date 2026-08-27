class ReviewModel {
  final String id;
  final String userName;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final String? bookingId;
  final String? replyText;
  final DateTime? replyAt;

  const ReviewModel({
    required this.id,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.bookingId,
    this.replyText,
    this.replyAt,
  });

  ReviewModel copyWith({String? replyText, DateTime? replyAt}) => ReviewModel(
        id: id,
        userName: userName,
        rating: rating,
        comment: comment,
        createdAt: createdAt,
        bookingId: bookingId,
        replyText: replyText ?? this.replyText,
        replyAt: replyAt ?? this.replyAt,
      );
}

class ReviewSummaryModel {
  final double averageRating;
  final int totalReviews;
  final Map<String, int> distribution;

  const ReviewSummaryModel({
    required this.averageRating,
    required this.totalReviews,
    required this.distribution,
  });
}
