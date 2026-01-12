import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../../../domain/entities/rental.dart';
import '../../services/session_service.dart';

/// API-based Rentals Repository
/// Communicates with backend to manage rentals
class RentalsRepositoryApi {
  final String baseUrl;
  final SessionService sessionService;

  RentalsRepositoryApi({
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
        'start_date': startDate
            .toIso8601String()
            .split('T')[0], // YYYY-MM-DD format for date type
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

        // Convert backend rentals to Rental objects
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

  Future<Rental?> getRentalById(int rentalId) async {
    developer.log('🔵 RENTALS API: Loading rental by ID: $rentalId',
        name: 'RentalsAPI');

    try {
      // Note: Backend uses UUID, but we're storing hash, so we need to fetch all and filter
      // This is a limitation of the current approach - consider storing UUID strings
      final rentals =
          await getRentals(0); // userId not needed, backend uses JWT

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

  /// Update rental dates and locations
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

  Future<void> updateRentalStatus(String rentalId, String status) async {
    print('\n═══════════════════════════════════════');
    print('🔄 RENTALS: UPDATE STATUS');
    print('═══════════════════════════════════════');
    print('🆔 Rental ID: $rentalId');
    print('📊 New Status: $status');

    try {
      final url = Uri.parse('$baseUrl/api/client/rentals/$rentalId/status');
      print('🌐 Request URL: $url');

      final requestBody = {'status': status};
      print('📦 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.put(
        url,
        headers: _authHeaders,
        body: jsonEncode(requestBody),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ SUCCESS: Rental status updated!');
        print('═══════════════════════════════════════\n');
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(error['message'] ?? 'Failed to update rental status');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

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

      if (response.statusCode == 200) {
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

  /// Helper method to convert backend JSON to Rental object
  Rental _rentalFromJson(Map<String, dynamic> json) {
    try {
      // Parse status
      RentalStatus status;
      final statusStr =
          (json['status'] as String? ?? 'pending_approval').toLowerCase();
      switch (statusStr) {
        case 'pending_approval':
          status = RentalStatus.pendingApproval;
          break;
        case 'reserved':
          status = RentalStatus.reserved;
          break;
        case 'rented':
          status = RentalStatus.rented;
          break;
        case 'completed':
          status = RentalStatus.completed;
          break;
        case 'cancelled':
          status = RentalStatus.cancelled;
          break;
        case 'overdue':
          status = RentalStatus.overdue;
          break;
        default:
          status = RentalStatus.pendingApproval;
      }

      // Build car title from brand, model, year
      final brand = json['brand'] as String? ?? 'Unknown';
      final model = json['model'] as String? ?? 'Car';
      final year = json['year']?.toString() ?? '';
      final carTitle = '$brand $model $year'.trim();

      // Parse dates - handle both date-only and timestamp formats
      final startDateStr = json['start_date'] as String;
      final endDateStr = json['end_date'] as String;
      final startDate =
          DateTime.parse(startDateStr.split('T')[0]); // Take only date part
      final endDate =
          DateTime.parse(endDateStr.split('T')[0]); // Take only date part

      // Safe numeric parsing
      final totalPrice = json['total_price'];
      final price = totalPrice is num
          ? totalPrice.toDouble()
          : (totalPrice is String ? double.tryParse(totalPrice) ?? 0.0 : 0.0);

      final avgRating = json['average_rating'];
      final rating = avgRating is num
          ? avgRating.toDouble()
          : (avgRating is String ? double.tryParse(avgRating) ?? 0.0 : 0.0);

      return Rental(
        id: json['id'] as String,
        userId: json['customer_id'] as String,
        carId: json['car_id'] as String,
        title: carTitle,
        startDate: startDate,
        endDate: endDate,
        price: price,
        status: status,
        pickupLocation: json['pickup_location'] as String? ?? 'Not specified',
        dropoffLocation: json['return_location'] as String? ?? 'Not specified',
        imageAsset: json['main_image'] as String? ?? '',
        provider: json['agency_name'] as String? ?? 'Unknown Provider',
        rating: rating,
      );
    } catch (e, stackTrace) {
      print('❌ ERROR parsing rental JSON: $e');
      print('📦 JSON data: $json');
      print('Stack: $stackTrace');
      rethrow;
    }
  }

  Future<List<Rental>> getActiveRentals(int userId) async {
    print('\n═══════════════════════════════════════');
    print('⚡ RENTALS: GET ACTIVE RENTALS');
    print('═══════════════════════════════════════');
    print('👤 User ID: $userId');

    try {
      final url = Uri.parse('$baseUrl/api/client/rentals/active');
      print('🌐 Request URL: $url');

      final response = await http.get(url, headers: _authHeaders);

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📦 Response Data: $data');

        final List<dynamic> rentalsData =
            (data['rentals'] ?? []) as List<dynamic>;

        print('✅ SUCCESS: Loaded ${rentalsData.length} active rentals');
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
        throw Exception(error['message'] ?? 'Failed to load active rentals');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  Future<int> getRentalsCount(int userId) async {
    print('\n═══════════════════════════════════════');
    print('🔢 RENTALS: GET COUNT');
    print('═══════════════════════════════════════');
    print('👤 User ID: $userId');

    try {
      final rentals = await getRentals(userId);
      print('✅ Total count: ${rentals.length}');
      print('═══════════════════════════════════════\n');
      return rentals.length;
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      return 0;
    }
  }

  /// Get car details including available locations
  Future<Map<String, dynamic>> getCarDetails(String carId) async {
    try {
      final url = Uri.parse('$baseUrl/api/client/cars/$carId');
      final response = await http.get(url, headers: _authHeaders);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['car'] ?? {};
      } else {
        throw Exception('Failed to load car details');
      }
    } catch (e) {
      print('❌ Error loading car details: $e');
      rethrow;
    }
  }
}
