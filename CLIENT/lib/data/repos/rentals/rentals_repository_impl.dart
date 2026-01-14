import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../../../domain/entities/rental.dart';
import '../../services/session_service.dart';
import 'rentals_repository.dart';

/// Rentals Repository Implementation
/// Handles all API communication with the backend for rental operations
class RentalsRepositoryImpl implements RentalsRepository {
  /// Helper to convert JSON to Rental
  Rental _rentalFromJson(Map<String, dynamic> json) {
    return Rental.fromMap(json);
  }

  final String baseUrl;
  final SessionService sessionService;

  @override
  Future<void> deleteRental(String rentalId) async {
    print('\n═══════════════════════════════════════');
    print('🗑️ RENTALS: DELETE RENTAL');
    print('═══════════════════════════════════════');
    print('🆔 Rental ID: $rentalId');

    try {
      final url = Uri.parse('$baseUrl/api/client/rentals/$rentalId');
      print('🌐 Request URL: $url');

      final response = await http.delete(
        url,
        headers: _authHeaders,
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ SUCCESS: Rental deleted!');
        print('═══════════════════════════════════════\n');
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(error['message'] ?? 'Failed to delete rental');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  @override
  Future<List<Rental>> getActiveRentals(int userId) async {
    print('\n═══════════════════════════════════════');
    print('📋 RENTALS: GET ACTIVE RENTALS');
    print('═══════════════════════════════════════');
    print('👤 User ID: $userId');

    try {
      final url = Uri.parse('$baseUrl/api/client/rentals?status=active');
      print('🌐 Request URL: $url');

      final response = await http.get(url, headers: _authHeaders);

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📦 Response Data: $data');

        final List<dynamic> rentalsData =
            (data['rentals'] ?? []) as List<dynamic>;

        print('✅ SUCCESS: Loaded ${rentalsData.length} active rentals');
        print('═══════════════════════════════════════\n');

        return rentalsData.map((item) => _rentalFromJson(item)).toList();
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(error['message'] ?? 'Failed to load active rentals');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> getCarDetails(String carId) async {
    print('\n═══════════════════════════════════════');
    print('🚗 RENTALS: GET CAR DETAILS');
    print('═══════════════════════════════════════');
    print('🆔 Car ID: $carId');

    try {
      final url = Uri.parse('$baseUrl/api/client/cars/$carId');
      print('🌐 Request URL: $url');

      final response = await http.get(url, headers: _authHeaders);

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ SUCCESS: Car details loaded!');
        print('═══════════════════════════════════════\n');
        return data['car'] as Map<String, dynamic>;
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(error['message'] ?? 'Failed to load car details');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  @override
  Future<int> getRentalsCount(int userId) async {
    print('\n═══════════════════════════════════════');
    print('📊 RENTALS: GET RENTALS COUNT');
    print('═══════════════════════════════════════');
    print('👤 User ID: $userId');

    try {
      final url =
          Uri.parse('$baseUrl/api/client/rentals/count?user_id=$userId');
      print('🌐 Request URL: $url');

      final response = await http.get(url, headers: _authHeaders);

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final count = data['count'] as int;
        print('✅ SUCCESS: Rentals count loaded!');
        print('═══════════════════════════════════════\n');
        return count;
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(error['message'] ?? 'Failed to load rentals count');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  RentalsRepositoryImpl({
    required this.baseUrl,
    required this.sessionService,
  });

  /// Get authorization header with JWT token
  Map<String, String> get _authHeaders {
    final token = SessionService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<int> addRental({
    required int userId,
    required String carId,
    required DateTime startDate,
    required DateTime endDate,
    required double price,
    String status = 'active',
    String? pickupLocation,
    String? dropoffLocation,
  }) async {
    print('\n═══════════════════════════════════════');
    print('🚗 RENTALS: CREATE RENTAL');
    print('═══════════════════════════════════════');
    print('📝 Car ID: $carId');
    print('👤 User ID: $userId');
    print('📅 Start: ${startDate.toLocal()}');
    print('📅 End: ${endDate.toLocal()}');
    print('💰 Price: \$$price');
    print('📍 Pickup: ${pickupLocation ?? 'Not specified'}');
    print('📍 Dropoff: ${dropoffLocation ?? 'Not specified'}');

    try {
      final url = Uri.parse('$baseUrl/api/client/rentals');
      final requestBody = {
        'car_id': carId,
        'start_date': startDate.toIso8601String().split('T')[0],
        'end_date': endDate.toIso8601String().split('T')[0],
        'total_price': price,
        if (pickupLocation != null) 'pickup_location': pickupLocation,
        if (dropoffLocation != null) 'return_location': dropoffLocation,
      };

      print('🌐 Request URL: $url');
      print('📦 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        url,
        headers: _authHeaders,
        body: jsonEncode(requestBody),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final rentalId = data['rental']['id'];
        print('✅ SUCCESS: Rental created!');
        print('🆔 Rental ID: $rentalId');
        print('═══════════════════════════════════════\n');

        // Return a hash of the UUID for compatibility with int-based code
        return rentalId.hashCode;
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(error['message'] ?? 'Failed to create rental');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  @override
  Future<List<Rental>> getRentals(int userId) async {
    print('\n═══════════════════════════════════════');
    print('📋 RENTALS: GET ALL RENTALS');
    print('═══════════════════════════════════════');
    print('👤 User ID: $userId');

    try {
      final url = Uri.parse('$baseUrl/api/client/rentals');
      print('🌐 Request URL: $url');

      final response = await http.get(url, headers: _authHeaders);

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📦 Response Data: $data');

        final List<dynamic> rentalsData =
            (data['rentals'] ?? []) as List<dynamic>;

        print('✅ SUCCESS: Loaded ${rentalsData.length} rentals');
        for (var i = 0; i < rentalsData.length; i++) {
          final rental = rentalsData[i];
          print(
              '   ${i + 1}. ID: ${rental['id']} - Car: ${rental['car_id']} - Status: ${rental['status']}');
        }
        print('═══════════════════════════════════════\n');

        return rentalsData.map((item) => _rentalFromJson(item)).toList();
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(error['message'] ?? 'Failed to load rentals');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  @override
  Future<Rental?> getRentalById(int rentalId) async {
    developer.log('🔵 RENTALS API: Loading rental by ID: $rentalId',
        name: 'RentalsAPI');

    try {
      final rentals = await getRentals(0);
      final rental = rentals.firstWhere(
        (r) => r.id == rentalId,
        orElse: () => throw Exception('Rental not found'),
      );

      developer.log('✅ RENTALS API: Rental loaded', name: 'RentalsAPI');
      return rental;
    } catch (e) {
      developer.log('❌ RENTALS API: Error - $e', name: 'RentalsAPI');
      return null;
    }
  }

  @override
  Future<bool> updateRental({
    required String rentalId,
    required DateTime startDate,
    required DateTime endDate,
    required String pickupLocation,
    required String dropoffLocation,
  }) async {
    print('\n═══════════════════════════════════════');
    print('🔄 RENTALS: UPDATE RENTAL');
    print('═══════════════════════════════════════');
    print('🆔 Rental ID: $rentalId');
    print('📅 Start: ${startDate.toLocal()}');
    print('📅 End: ${endDate.toLocal()}');
    print('📍 Pickup: $pickupLocation');
    print('📍 Dropoff: $dropoffLocation');

    try {
      final url = Uri.parse('$baseUrl/api/client/rentals/$rentalId');
      print('🌐 Request URL: $url');

      final requestBody = {
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'pickup_location': pickupLocation,
        'dropoff_location': dropoffLocation,
      };
      print('📦 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.put(
        url,
        headers: _authHeaders,
        body: jsonEncode(requestBody),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ SUCCESS: Rental updated!');
        print('═══════════════════════════════════════\n');
        return true;
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(error['message'] ?? 'Failed to update rental');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      return false;
    }
  }

  @override
  Future<void> updateRentalStatus(String rentalId, String status) async {
    print('\n═══════════════════════════════════════');
    print('🔄 RENTALS: UPDATE STATUS');
    print('═══════════════════════════════════════');
    // TODO: Implement this method or complete its logic as needed.
  }
}
