/// Dashboard Repository Interface
/// Defines contract for managing dashboard statistics
abstract class DashboardRepository {
  Future<Map<String, dynamic>> getDashboardStats();
}
