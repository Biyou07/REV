/// Cars Repository Interface
/// Defines contract for managing agency's car inventory
/// All implementations must provide these methods
abstract class CarsRepository {
  /// Get all cars for the logged-in agency
  Future<List<Map<String, dynamic>>> getCars();

  /// Get a specific car by ID
  Future<Map<String, dynamic>> getCarById(String carId);

  /// Create a new car listing
  Future<Map<String, dynamic>> createCar(Map<String, dynamic> carData);

  /// Update an existing car
  Future<Map<String, dynamic>> updateCar(
    String carId,
    Map<String, dynamic> carData,
  );

  /// Delete a car from inventory
  Future<void> deleteCar(String carId);

  /// Upload images for a car
  Future<void> uploadCarImages(String carId, List<dynamic> images);
}
