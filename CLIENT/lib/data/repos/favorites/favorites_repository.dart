import '../../models/car_model.dart';

/// Favorites Repository Interface
/// Defines contract for managing user favorites
abstract class FavoritesRepository {
  /// Add a car to favorites
  Future<void> addFavorite(int userId, String carId);

  /// Remove a car from favorites
  Future<void> removeFavorite(int userId, String carId);

  /// Get all favorite cars for a user
  Future<List<CarPreview>> getFavorites(int userId);

  /// Check if a car is favorited
  Future<bool> isFavorite(int userId, String carId);

  /// Clear all favorites for a user
  Future<void> clearFavorites(int userId);

  /// Get count of favorites for a user
  Future<int> getFavoritesCount(int userId);
}
