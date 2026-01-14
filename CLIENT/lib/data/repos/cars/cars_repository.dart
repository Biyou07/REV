import '../../models/car_model.dart';

/// Cars Repository Interface
/// Defines contract for managing car browsing and search operations
abstract class CarsRepository {
  /// Known categories for the home screen
  static const List<String> homeCategories = [
    'event',
    'family',
    'vacation',
    'business',
    'airport transfer',
    'adventure / off-road',
    'luxury / vip',
    'daily commute',
  ];

  /// Get all cars or filter by category
  Future<List<CarPreview>> getCars({String? category});

  /// Get car by ID with full details
  Future<CarDetails?> getCarById(String carId);

  /// Search cars with filters
  Future<List<CarPreview>> searchCars({
    String? query,
    String? category,
    String? transmission,
    String? fuelType,
    String? bodyType,
    int? minYear,
    int? maxYear,
    int? minSeats,
    int? maxSeats,
    String? agency,
  });

  /// Get cars by specific category
  Future<List<CarPreview>> getCarsByCategory(String category);

  /// Get all registered agencies
  Future<List<String>> getAgencies();
}
