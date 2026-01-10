/// Dashboard Repository Interface
/// Defines contract for fetching dashboard statistics and analytics
/// All implementations must provide these methods
abstract class DashboardRepository {
  /// Get comprehensive dashboard statistics
  /// Includes rental stats, car count, revenue, etc.
  Future<Map<String, dynamic>> getDashboardStats();
}
