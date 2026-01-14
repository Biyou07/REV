import 'dart:convert';
import 'package:http/http.dart' as http;
import 'rentals_repository.dart';
import '../../services/session_service.dart';
import '../../../core/constants.dart';

/// Rentals Repository Implementation
/// Handles all API communication with the backend for agency rental management
/// Implements HTTP requests to /api/agency/rentals endpoints
class RentalsRepositoryImpl implements RentalsRepository {
  final String baseUrl;

  RentalsRepositoryImpl({this.baseUrl = AppConstants.agencyApiBaseUrl});

  /// Helper method to get authorization headers
  Map<String, String> _getHeaders() {
    final token = SessionService.getToken();
    if (token == null) {
      throw Exception('Not authenticated');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// GET /api/agency/rentals
  /// Fetch all rental requests for the agency's cars
  @override
  Future<List<Map<String, dynamic>>> getRentals() async {
    try {
      final url = Uri.parse('$baseUrl/rentals');
      print('🌐 GET RENTALS: $url');

      final response = await http.get(url, headers: _getHeaders());
      print('📨 Response: ${response.statusCode}');

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final rentals = (data['rentals'] as List)
            .map((rental) => rental as Map<String, dynamic>)
            .toList();
        print('✅ Fetched ${rentals.length} rental requests');
        return rentals;
      } else {
        final message = data['message'] ?? 'Failed to fetch rentals';
        throw Exception(message);
      }
    } catch (e) {
      print('❌ GET RENTALS ERROR: $e');
      rethrow;
    }
  }

  /// GET /api/agency/rentals/:id
  /// Fetch a specific rental request by ID
  @override
  Future<Map<String, dynamic>> getRentalById(String rentalId) async {
    try {
      final url = Uri.parse('$baseUrl/rentals/$rentalId');
      print('🌐 GET RENTAL BY ID: $url');

      final response = await http.get(url, headers: _getHeaders());
      print('📨 Response: ${response.statusCode}');

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final rental = data['rental'] as Map<String, dynamic>;
        print('✅ Rental fetched: ID ${rental['id']}');
        return rental;
      } else {
        final message = data['message'] ?? 'Failed to fetch rental';
        throw Exception(message);
      }
    } catch (e) {
      print('❌ GET RENTAL ERROR: $e');
      rethrow;
    }
  }

  /// PATCH /api/agency/rentals/:id/status
  /// Update rental status (approve, reject, active, completed, cancelled)
  @override
  Future<Map<String, dynamic>> updateRentalStatus(
    String rentalId,
    String status,
  ) async {
    try {
      final url = Uri.parse('$baseUrl/rentals/$rentalId/status');
      print('🌐 UPDATE RENTAL STATUS: $url');
      print('📦 New status: $status');

      final response = await http.patch(
        url,
        headers: _getHeaders(),
        body: jsonEncode({'status': status}),
      );
      print('📨 Response: ${response.statusCode}');

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final rental = data['rental'] as Map<String, dynamic>;
        print('✅ Rental status updated to: $status');
        return rental;
      } else {
        final message = data['message'] ?? 'Failed to update rental status';
        throw Exception(message);
      }
    } catch (e) {
      print('❌ UPDATE RENTAL STATUS ERROR: $e');
      rethrow;
    }
  }

  /// GET /api/agency/rentals/stats
  /// Get rental statistics for dashboard
  @override
  Future<Map<String, dynamic>> getRentalStats() async {
    try {
      final url = Uri.parse('$baseUrl/rentals/stats');
      print('🌐 GET RENTAL STATS: $url');

      final response = await http.get(url, headers: _getHeaders());
      print('📨 Response: ${response.statusCode}');

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final stats = data['stats'] as Map<String, dynamic>;
        print('✅ Stats fetched: $stats');
        return stats;
      } else {
        final message = data['message'] ?? 'Failed to fetch stats';
        throw Exception(message);
      }
    } catch (e) {
      print('❌ GET STATS ERROR: $e');
      rethrow;
    }
  }
}
