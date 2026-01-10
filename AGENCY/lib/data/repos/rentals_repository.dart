/// Rentals Repository Interface
/// Defines contract for managing rental requests from customers
/// All implementations must provide these methods
abstract class RentalsRepository {
  /// Get all rental requests for agency's cars
  Future<List<Map<String, dynamic>>> getRentals();

  /// Get a specific rental request by ID
  Future<Map<String, dynamic>> getRentalById(String rentalId);

  /// Update rental status (approve, reject, complete, etc.)
  Future<Map<String, dynamic>> updateRentalStatus(
    String rentalId,
    String status,
  );

  /// Get rental statistics for dashboard
  Future<Map<String, dynamic>> getRentalStats();
}
