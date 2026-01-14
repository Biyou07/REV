import '../../../domain/entities/rental.dart';

/// Rentals Repository Interface
/// Defines contract for managing rental operations
abstract class RentalsRepository {
  /// Create a new rental
  Future<int> addRental({
    required int userId,
    required String carId,
    required DateTime startDate,
    required DateTime endDate,
    required double price,
    String status = 'active',
    String? pickupLocation,
    String? dropoffLocation,
  });

  /// Get all rentals for a user
  Future<List<Rental>> getRentals(int userId);

  /// Get a specific rental by ID
  Future<Rental?> getRentalById(int rentalId);

  /// Update rental dates and locations
  Future<bool> updateRental({
    required String rentalId,
    required DateTime startDate,
    required DateTime endDate,
    required String pickupLocation,
    required String dropoffLocation,
  });

  /// Update rental status
  Future<void> updateRentalStatus(String rentalId, String status);

  /// Delete a rental
  Future<void> deleteRental(String rentalId);

  /// Get active rentals for a user
  Future<List<Rental>> getActiveRentals(int userId);

  /// Get count of rentals for a user
  Future<int> getRentalsCount(int userId);

  /// Get car details including available locations
  Future<Map<String, dynamic>> getCarDetails(String carId);
}
