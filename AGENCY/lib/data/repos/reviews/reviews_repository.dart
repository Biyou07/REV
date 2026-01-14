/// Reviews Repository Interface
/// Defines contract for managing review operations
abstract class ReviewsRepository {
  /// Get all reviews for a specific car
  Future<List<dynamic>> getCarReviews(String carId);
}
