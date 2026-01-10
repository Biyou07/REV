import 'rentals_repository.dart';
import 'rentals_repository_impl.dart';

/// Dashboard Repository Implementation
/// Aggregates data from various sources for dashboard display
/// Uses existing repositories to fetch statistics
class DashboardRepositoryImpl implements DashboardRepository {
  final RentalsRepository rentalsRepository;

  DashboardRepositoryImpl({RentalsRepository? rentalsRepository})
    : rentalsRepository = rentalsRepository ?? RentalsRepositoryImpl();

  /// Get comprehensive dashboard statistics
  /// Returns rental stats that can be displayed on dashboard
  @override
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      print('📊 Fetching dashboard stats...');

      // Get rental statistics from backend
      final rentalStats = await rentalsRepository.getRentalStats();

      print('✅ Dashboard stats fetched successfully');

      // Return aggregated stats
      return {
        'total_rentals': rentalStats['total_rentals'] ?? 0,
        'pending_requests': rentalStats['pending_requests'] ?? 0,
        'active_rentals': rentalStats['active_rentals'] ?? 0,
        'completed_rentals': rentalStats['completed_rentals'] ?? 0,
        'total_revenue': rentalStats['total_revenue'] ?? '0.00',
        'pending_revenue': rentalStats['pending_revenue'] ?? '0.00',
      };
    } catch (e) {
      print('❌ GET DASHBOARD STATS ERROR: $e');
      rethrow;
    }
  }
}
