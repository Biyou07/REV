import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/session_service.dart';
import '../../models/car_model.dart';

/// Cars Repository API - handles all car-related API operations
class CarsRepositoryApi {
  static const String baseUrl = 'http://localhost:3000/api/client/cars';

  /// Get all cars or filter by category
  /// [category] optional category filter (e.g., 'event', 'family', 'vacation')
  Future<List<CarPreview>> getCars({String? category}) async {
    print('\n═══════════════════════════════════════════════════════════');
    print('🔵 API REQUEST: GET Cars');
    if (category != null && category.isNotEmpty) {
      print('📂 Category Filter: $category');
    } else {
      print('📂 Category Filter: all');
    }
    print('═══════════════════════════════════════════════════════════');

    try {
      final token = SessionService.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Build URL with optional category query parameter
      String url = baseUrl;
      if (category != null &&
          category.isNotEmpty &&
          category.toLowerCase() != 'all') {
        url = '$url?category=$category';
      }

      print('📡 URL: $url');
      print('🔑 Using Bearer Token: ${token.substring(0, 20)}...');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          final carsList = (data['cars'] as List)
              .map((json) => CarPreview.fromJson(json))
              .toList();

          print('✅ SUCCESS: Loaded ${carsList.length} cars');
          print(
              '═══════════════════════════════════════════════════════════\n');
          return carsList;
        } else {
          throw Exception(data['error'] ?? 'Failed to load cars');
        }
      } else {
        print('❌ FAILED: Status ${response.statusCode}');
        print('═══════════════════════════════════════════════════════════\n');
        throw Exception('Failed to load cars: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ ERROR: $e');
      print('═══════════════════════════════════════════════════════════\n');
      rethrow;
    }
  }

  /// Get car by ID with full details
  Future<CarDetails?> getCarById(String carId) async {
    print('\n═══════════════════════════════════════════════════════════');
    print('🔵 API REQUEST: GET Car Details');
    print('🆔 Car ID: $carId');
    print('═══════════════════════════════════════════════════════════');

    try {
      final token = SessionService.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = '$baseUrl/$carId';
      print('📡 URL: $url');
      print('🔑 Using Bearer Token: ${token.substring(0, 20)}...');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true && data['car'] != null) {
          final car = CarDetails.fromJson(data['car']);
          print('✅ SUCCESS: Loaded car details - ${car.brand} ${car.model}');
          print(
              '═══════════════════════════════════════════════════════════\n');
          return car;
        } else {
          throw Exception(data['error'] ?? 'Car not found');
        }
      } else if (response.statusCode == 404) {
        print('❌ Car not found');
        print('═══════════════════════════════════════════════════════════\n');
        return null;
      } else {
        print('❌ FAILED: Status ${response.statusCode}');
        print('═══════════════════════════════════════════════════════════\n');
        throw Exception('Failed to load car details: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ ERROR: $e');
      print('═══════════════════════════════════════════════════════════\n');
      rethrow;
    }
  }

  /// Search cars with filters
  Future<List<CarPreview>> searchCars({
    String? query,
    String? category,
    String? transmission,
    String? fuelType,
    String? bodyType,
    int? minYear,
    int? maxYear,
    int? minSeats,
    int? maxSeats,
    String? agency,
  }) async {
    print('\n═══════════════════════════════════════════════════════════');
    print('🔵 API REQUEST: Search Cars with Filters');
    if (query != null) print('🔍 Query: "$query"');
    if (category != null) print('📂 Category: $category');
    if (transmission != null) print('⚙️  Transmission: $transmission');
    if (fuelType != null) print('⛽ Fuel Type: $fuelType');
    if (bodyType != null) print('🚗 Body Type: $bodyType');
    if (minYear != null || maxYear != null)
      print('📅 Year: $minYear - $maxYear');
    if (minSeats != null || maxSeats != null)
      print('💺 Seats: $minSeats - $maxSeats');
    if (agency != null) print('🏢 Agency: $agency');
    print('═══════════════════════════════════════════════════════════');

    try {
      final token = SessionService.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Build query parameters
      final params = <String, String>{};
      if (query != null && query.isNotEmpty) params['q'] = query;
      if (category != null && category.isNotEmpty)
        params['category'] = category;
      if (transmission != null && transmission.isNotEmpty)
        params['transmission'] = transmission;
      if (fuelType != null && fuelType.isNotEmpty)
        params['fuelType'] = fuelType;
      if (bodyType != null && bodyType.isNotEmpty)
        params['bodyType'] = bodyType;
      if (minYear != null) params['minYear'] = minYear.toString();
      if (maxYear != null) params['maxYear'] = maxYear.toString();
      if (minSeats != null) params['minSeats'] = minSeats.toString();
      if (maxSeats != null) params['maxSeats'] = maxSeats.toString();
      if (agency != null && agency.isNotEmpty) params['agency'] = agency;

      final uri = Uri.parse('$baseUrl/search').replace(queryParameters: params);
      final url = uri.toString();

      print('📡 URL: $url');
      print('🔑 Using Bearer Token: ${token.substring(0, 20)}...');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          final carsList = (data['cars'] as List)
              .map((json) => CarPreview.fromJson(json))
              .toList();

          print('✅ SUCCESS: Found ${carsList.length} cars');
          print(
              '═══════════════════════════════════════════════════════════\n');
          return carsList;
        } else {
          throw Exception(data['error'] ?? 'Search failed');
        }
      } else {
        print('❌ FAILED: Status ${response.statusCode}');
        print('═══════════════════════════════════════════════════════════\n');
        throw Exception('Search failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ ERROR: $e');
      print('═══════════════════════════════════════════════════════════\n');
      rethrow;
    }
  }

  /// Get cars by specific category
  Future<List<CarPreview>> getCarsByCategory(String category) async {
    print('\n═══════════════════════════════════════════════════════════');
    print('🔵 API REQUEST: GET Cars by Category');
    print('📂 Category: $category');
    print('═══════════════════════════════════════════════════════════');

    try {
      final token = SessionService.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = '$baseUrl/category/$category';
      print('📡 URL: $url');
      print('🔑 Using Bearer Token: ${token.substring(0, 20)}...');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          final carsList = (data['cars'] as List)
              .map((json) => CarPreview.fromJson(json))
              .toList();

          print(
              '✅ SUCCESS: Loaded ${carsList.length} cars in category "$category"');
          print(
              '═══════════════════════════════════════════════════════════\n');
          return carsList;
        } else {
          throw Exception(data['error'] ?? 'Failed to load cars');
        }
      } else {
        print('❌ FAILED: Status ${response.statusCode}');
        print('═══════════════════════════════════════════════════════════\n');
        throw Exception('Failed to load cars: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ ERROR: $e');
      print('═══════════════════════════════════════════════════════════\n');
      rethrow;
    }
  }

  /// Known categories for the home screen
  static const List<String> homeCategories = [
    'event',
    'family',
    'vacation',
    'business',
    'airport transfer',
    'adventure / off-road',
    'luxury / vip',
    'daily commute',
  ];

  /// Get all registered agencies
  Future<List<String>> getAgencies() async {
    print('\n═══════════════════════════════════════════════════════════');
    print('🏢 AGENCIES: GET ALL AGENCIES');
    print('═══════════════════════════════════════════════════════════');

    try {
      final token = SessionService.getToken();

      if (token == null) {
        print('❌ FAILED: No token found');
        print('═══════════════════════════════════════════════════════════\n');
        throw Exception('Authentication required');
      }

      final url = '$baseUrl/agencies';
      print('📡 URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          final agencies = (data['agencies'] as List)
              .map((agency) => agency['name'] as String)
              .toList();

          print('✅ SUCCESS: Loaded ${agencies.length} agencies');
          print('📋 Agencies: ${agencies.join(", ")}');
          print(
              '═══════════════════════════════════════════════════════════\n');
          return agencies;
        } else {
          throw Exception(data['error'] ?? 'Failed to load agencies');
        }
      } else {
        print('❌ FAILED: Status ${response.statusCode}');
        print('═══════════════════════════════════════════════════════════\n');
        throw Exception('Failed to load agencies: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ ERROR: $e');
      print('═══════════════════════════════════════════════════════════\n');
      rethrow;
    }
  }
}
