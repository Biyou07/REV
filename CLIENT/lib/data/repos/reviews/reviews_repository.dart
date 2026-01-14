/// Reviews Repository Interface and Review model
abstract class ReviewsRepository {
  Future<void> submitReview({
    required String rentalId,
    required String carId,
    required int rating,
    String? comment,
  });

  Future<bool> hasReviewed(String rentalId);

  Future<List<dynamic>> getCarReviews(String carId);

  Future<Review?> getUserReview(String rentalId);

  Future<void> updateReview({
    required String reviewId,
    required int rating,
    String? comment,
  });
}

class Review {
  final String id;
  final String rentalId;
  final String carId;
  final String userId;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final DateTime updatedAt;

  Review({
    required this.id,
    required this.rentalId,
    required this.carId,
    required this.userId,
    required this.rating,
    this.comment,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      rentalId: json['rental_id'] as String,
      carId: json['car_id'] as String,
      userId: json['user_id'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}
