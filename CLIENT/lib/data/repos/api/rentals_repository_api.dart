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
    required int carId,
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
        'carId': carId,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'totalPrice': price,
        'status': status,
        'pickupLocation': pickupLocation,
        'dropoffLocation': dropoffLocation,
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

  Future<void> updateRentalStatus(int rentalId, String status) async {
    developer.log(
        '🔵 RENTALS API: Updating rental status - ID: $rentalId, status: $status',
        name: 'RentalsAPI');

    try {
      // Get the rental first to find its UUID
      final rental = await getRentalById(rentalId);
      if (rental == null) {
        throw Exception('Rental not found');
      }

      // Note: This is a workaround - ideally we'd store UUIDs
      // For now, we'll need to update the backend call structure
      // Let me create a helper method to store UUID mappings

      developer.log('⚠️ RENTALS API: UUID mapping needed for update',
          name: 'RentalsAPI');
      throw UnimplementedError(
          'Status update requires UUID - implement UUID storage');
    } catch (e) {
      developer.log('❌ RENTALS API: Error - $e', name: 'RentalsAPI');
      rethrow;
    }
  }

  Future<void> deleteRental(int rentalId) async {
    developer.log('🔵 RENTALS API: Deleting rental - ID: $rentalId',
        name: 'RentalsAPI');

    try {
      developer.log('⚠️ RENTALS API: UUID mapping needed for delete',
          name: 'RentalsAPI');
      throw UnimplementedError('Delete requires UUID - implement UUID storage');
    } catch (e) {
      developer.log('❌ RENTALS API: Error - $e', name: 'RentalsAPI');
      rethrow;
    }
  }

  /// Helper method to convert backend JSON to Rental object
  Rental _rentalFromJson(Map<String, dynamic> json) {
    // Parse status
    RentalStatus status;
    final statusStr = (json['status'] as String).toLowerCase();
    switch (statusStr) {
      case 'active':
        status = RentalStatus.active;
        break;
      case 'completed':
        status = RentalStatus.completed;
        break;
      case 'cancelled':
        status = RentalStatus.cancelled;
        break;
      default:
        status = RentalStatus.active;
    }

    return Rental(
      id: json['id'].toString().hashCode, // Hash UUID for int compatibility
      userId: json['customer_id'].toString().hashCode,
      carId: json['car_id'] as int,
      title: json['car_name'] as String? ?? 'Unknown Car',
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      price: (json['total_price'] as num).toDouble(),
      status: status,
      pickupLocation: json['pickup_location'] as String? ?? 'Pickup Location',
      dropoffLocation:
          json['dropoff_location'] as String? ?? 'Dropoff Location',
      imageAsset: json['car_image'] as String? ?? '',
      provider: json['agency_name'] as String? ?? 'Unknown Provider',
      rating: (json['car_rating'] as num?)?.toDouble() ?? 0.0,
    );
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
}
