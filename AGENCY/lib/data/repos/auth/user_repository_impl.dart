import 'dart:convert';
import 'package:http/http.dart' as http;
import 'user_repository.dart';
import '../../services/session_service.dart';
import '../../../core/constants.dart';

/// User Repository Implementation
/// Handles all API communication with the backend for agency user authentication
/// Implements the UserRepository interface using HTTP requests
class UserRepositoryImpl implements UserRepository {
  // Backend API base URL - same endpoint as client app but with role='agency'
  final String baseUrl;

  UserRepositoryImpl({this.baseUrl = AppConstants.clientApiBaseUrl});

  /// Sign up a new agency user via backend API
  /// POST /users/register
  /// Request body: { firstName, lastName, email, password, agencyName, phone?, address?, role: "agency" }
  /// Response: { success: true, userId: "uuid", message: "User created successfully" }
  /// Throws exception on error with appropriate message
  @override
  Future<String> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String agencyName,
    String? phone,
    String? address,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/users/register');
      print('🌐 REPOSITORY: Making request to: $url');

      // Prepare request body with all agency user data
      final body = {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
        'agency_name': agencyName,
        'role': 'agency', // Default role to agency
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (address != null && address.isNotEmpty) 'address': address,
      };
      print('📦 Request body: ${jsonEncode(body).replaceAll(password, "***")}');

      // Send POST request to backend
      print('⏳ Sending POST request...');
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              print('⏰ Request timed out after 10 seconds');
              throw Exception('Request timeout - check if backend is running');
            },
          );
      print('📨 Response received: Status ${response.statusCode}');
      print('📨 Response body: ${response.body}');

      // Parse response
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      // Handle different HTTP status codes
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Success - extract user ID and token from response
        final userId = data['userId']?.toString() ?? data['id']?.toString();
        final token = data['token'];

        if (userId == null) {
          throw Exception('User created but ID not returned');
        }

        // Store token in session for authenticated requests
        if (token != null) {
          print('🔑 Storing authentication token');
          SessionService.setToken(token);
        }

        return userId;
      } else if (response.statusCode == 409) {
        // Conflict - email already exists
        throw Exception('Email already exists');
      } else if (response.statusCode == 400) {
        // Bad request - validation error
        final message = data['message'] ?? 'Invalid data provided';
        throw Exception(message);
      } else {
        // Other errors
        final message = data['message'] ?? 'Signup failed';
        throw Exception(message);
      }
    } catch (e) {
      // Network errors, parsing errors, or thrown exceptions
      print('❌ REPOSITORY ERROR: $e');
      if (e.toString().contains('Email already exists')) {
        rethrow;
      }
      throw Exception('Network error: ${e.toString()}');
    }
  }

  /// Login an existing agency user via backend API
  /// POST /users/login
  /// Request body: { email, password, role: "agency" }
  /// Response: { success: true, userId: "uuid", token: "jwt_token" }
  /// Throws exception on error with appropriate message
  @override
  Future<String> login({
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/users/login');
      print('🌐 REPOSITORY: Making request to: $url');

      // Prepare request body with agency role
      final body = {
        'email': email,
        'password': password,
        'role': 'agency', // Only allow agency role login
      };
      print('📦 Request body: ${jsonEncode(body).replaceAll(password, "***")}');

      // Send POST request to backend
      print('⏳ Sending POST request...');
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              print('⏰ Request timed out after 10 seconds');
              throw Exception('Request timeout - check if backend is running');
            },
          );
      print('📨 Response received: Status ${response.statusCode}');
      print('📨 Response body: ${response.body}');

      // Parse response
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      // Handle different HTTP status codes
      if (response.statusCode == 200) {
        // Success - extract user ID and token from response
        final userId = data['userId']?.toString() ?? data['id']?.toString();
        final token = data['token'];

        if (userId == null) {
          throw Exception('Login successful but user ID not returned');
        }

        // Store token in session for authenticated requests
        if (token != null) {
          print('🔑 Storing authentication token');
          SessionService.setToken(token);
        }

        return userId;
      } else if (response.statusCode == 401) {
        // Unauthorized - invalid credentials
        throw Exception('Invalid email or password');
      } else if (response.statusCode == 400) {
        // Bad request
        final message = data['message'] ?? 'Invalid request';
        throw Exception(message);
      } else {
        // Other errors
        final message = data['message'] ?? 'Login failed';
        throw Exception(message);
      }
    } catch (e) {
      // Network errors, parsing errors, or thrown exceptions
      print('❌ REPOSITORY ERROR: $e');
      if (e.toString().contains('Invalid email or password')) {
        rethrow;
      }
      throw Exception('Network error: ${e.toString()}');
    }
  }
}
