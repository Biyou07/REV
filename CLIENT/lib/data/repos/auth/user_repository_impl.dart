import 'dart:convert';
import 'package:http/http.dart' as http;
import 'user_repository.dart';

/// User Repository Implementation
/// Handles all API communication with the backend for user authentication
/// Implements the UserRepository interface using HTTP requests
class UserRepositoryImpl implements UserRepository {
  // Backend API base URL - configured for macOS/iOS Simulator
  // For macOS/iOS Simulator: http://localhost:3000/api/client
  // For physical iOS device: http://172.20.10.2:3000/api/client (your Mac's IP)
  final String baseUrl;

  UserRepositoryImpl({this.baseUrl = 'http://localhost:3000/api/client'});

  /// Sign up a new user via backend API
  /// POST /users/register
  /// Request body: { firstName, lastName, email, password, phone?, licenseNumber? }
  /// Response: { success: true, userId: "uuid", message: "User created successfully" }
  /// Throws exception on error with appropriate message
  @override
  Future<String> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
    String? licenseNumber,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/users/register');
      print('🌐 REPOSITORY: Making request to: $url');

      // Prepare request body with all user data
      final body = {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (licenseNumber != null && licenseNumber.isNotEmpty)
          'license_number': licenseNumber,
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
        // Success - extract user ID from response
        if (data['userId'] != null) {
          return data['userId'].toString();
        } else if (data['id'] != null) {
          return data['id'].toString();
        } else {
          throw Exception('User created but ID not returned');
        }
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
      if (e.toString().contains('timeout')) {
        rethrow;
      }
      print('🔌 Network error - Is backend running at $baseUrl?');
      throw Exception(
          'Network error: Unable to connect to server. Check if backend is running.');
    }
  }

  /// Login user via backend API
  /// POST /users/login
  /// Request body: { email, password }
  /// Response: { success: true, userId: "uuid", token: "jwt_token" }
  @override
  Future<String> login({
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/users/login');

      final body = {
        'email': email,
        'password': password,
      };

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        if (data['userId'] != null) {
          return data['userId'].toString();
        } else if (data['id'] != null) {
          return data['id'].toString();
        } else {
          throw Exception('Login successful but user ID not returned');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Invalid email or password');
      } else {
        final message = data['message'] ?? 'Login failed';
        throw Exception(message);
      }
    } catch (e) {
      if (e.toString().contains('Invalid email or password')) {
        rethrow;
      }
      throw Exception('Network error: Unable to connect to server');
    }
  }

  /// Check if email exists via backend API
  /// GET /users/email-exists?email=user@example.com
  /// Response: { exists: true/false }
  @override
  Future<bool> emailExists(String email) async {
    try {
      final url = Uri.parse('$baseUrl/users/email-exists?email=$email');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['exists'] == true;
      }

      return false;
    } catch (e) {
      // On error, assume email doesn't exist to allow signup attempt
      return false;
    }
  }

  /// Get user profile by ID via backend API
  /// GET /users/:userId
  /// Response: { id, firstName, lastName, email, phone, licenseNumber, ... }
  @override
  Future<Map<String, dynamic>?> getUserById(String userId) async {
    try {
      final url = Uri.parse('$baseUrl/users/$userId');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Update user profile via backend API
  /// PUT /users/:userId
  /// Request body: { firstName?, lastName?, phone?, licenseNumber? }
  @override
  Future<void> updateUser({
    required String userId,
    String? firstName,
    String? lastName,
    String? phone,
    String? licenseNumber,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/users/$userId');

      final body = <String, dynamic>{};
      if (firstName != null) body['first_name'] = firstName;
      if (lastName != null) body['last_name'] = lastName;
      if (phone != null) body['phone'] = phone;
      if (licenseNumber != null) body['license_number'] = licenseNumber;

      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final message = data['message'] ?? 'Update failed';
        throw Exception(message);
      }
    } catch (e) {
      throw Exception('Failed to update user: ${e.toString()}');
    }
  }
}
