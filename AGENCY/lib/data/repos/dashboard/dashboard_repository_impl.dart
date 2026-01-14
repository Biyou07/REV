import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/session_service.dart';
import 'dashboard_repository.dart';

/// Dashboard Repository Implementation
/// Handles all API communication with the backend for dashboard operations
class DashboardRepositoryImpl implements DashboardRepository {
  final String baseUrl;

  DashboardRepositoryImpl({required this.baseUrl});

  @override
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final token = SessionService.getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/dashboard/stats'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['stats'];
      } else {
        throw Exception(
          'Failed to load dashboard stats: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching dashboard stats: $e');
    }
  }
}
