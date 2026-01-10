import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/session_manager.dart';
import '../../entities/agency_profile.dart';

/// Implementation of Agency Repository that connects to backend API
class AgencyRepositoryImpl {
  final String baseUrl;

  AgencyRepositoryImpl({required this.baseUrl});

  /// Get agency profile from backend
  Future<AgencyProfile> getAgencyProfile() async {
    print('🌐 REPOSITORY: Fetching agency profile');

    final token = SessionManager.getToken();
    if (token == null) {
      throw Exception('No authentication token found');
    }

    final userId = SessionManager.getUserId();
    print('👤 User ID: $userId');

    final response = await http.get(
      Uri.parse('$baseUrl/api/agency/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print('📨 Response status: ${response.statusCode}');
    print('📨 Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['success'] == true && data['profile'] != null) {
        final profile = data['profile'];

        return AgencyProfile(
          id: profile['id'] ?? '',
          firstName: profile['first_name'] ?? '',
          lastName: profile['last_name'] ?? '',
          email: profile['email'] ?? '',
          phone: profile['phone'] ?? '',
          agencyName: profile['agency_name'] ?? '',
          address: profile['address'] ?? '',
          averageRating: (profile['average_rating'] ?? 0).toDouble(),
          reviewsCount: profile['reviews_count'] ?? 0,
        );
      }

      throw Exception('Invalid response format');
    } else {
      final error = json.decode(response.body);
      throw Exception(error['message'] ?? 'Failed to fetch profile');
    }
  }

  /// Update agency profile in backend
  Future<AgencyProfile> updateAgencyProfile(AgencyProfile profile) async {
    print('🌐 REPOSITORY: Updating agency profile');

    final token = SessionManager.getToken();
    if (token == null) {
      throw Exception('No authentication token found');
    }

    final requestBody = {
      'first_name': profile.firstName,
      'last_name': profile.lastName,
      'email': profile.email,
      'phone': profile.phone,
      'agency_name': profile.agencyName,
      'address': profile.address,
    };

    print('📤 Request body: $requestBody');

    final response = await http.put(
      Uri.parse('$baseUrl/api/agency/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(requestBody),
    );

    print('📨 Response status: ${response.statusCode}');
    print('📨 Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['success'] == true && data['profile'] != null) {
        final updatedProfile = data['profile'];

        return AgencyProfile(
          id: updatedProfile['id'] ?? profile.id,
          firstName: updatedProfile['first_name'] ?? profile.firstName,
          lastName: updatedProfile['last_name'] ?? profile.lastName,
          email: updatedProfile['email'] ?? profile.email,
          phone: updatedProfile['phone'] ?? profile.phone,
          agencyName: updatedProfile['agency_name'] ?? profile.agencyName,
          address: updatedProfile['address'] ?? profile.address,
          averageRating: (updatedProfile['average_rating'] ?? 0).toDouble(),
          reviewsCount: updatedProfile['reviews_count'] ?? 0,
        );
      }

      throw Exception('Invalid response format');
    } else {
      final error = json.decode(response.body);
      throw Exception(error['message'] ?? 'Failed to update profile');
    }
  }

  /// Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    print('🌐 REPOSITORY: Changing password');

    final token = SessionManager.getToken();
    if (token == null) {
      throw Exception('No authentication token found');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/api/agency/profile/change-password'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'current_password': currentPassword,
        'new_password': newPassword,
      }),
    );

    print('📨 Response status: ${response.statusCode}');
    print('📨 Response body: ${response.body}');

    if (response.statusCode != 200) {
      final error = json.decode(response.body);
      throw Exception(error['message'] ?? 'Failed to change password');
    }
  }
}
