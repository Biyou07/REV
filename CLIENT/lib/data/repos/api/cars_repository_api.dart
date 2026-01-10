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

  /// Search cars by brand, model, or category
  Future<List<CarPreview>> searchCars(String query) async {
    print('\n═══════════════════════════════════════════════════════════');
    print('🔵 API REQUEST: Search Cars');
    print('🔍 Query: "$query"');
    print('═══════════════════════════════════════════════════════════');

    try {
      final token = SessionService.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = '$baseUrl/search?q=${Uri.encodeComponent(query)}';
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

          print('✅ SUCCESS: Found ${carsList.length} cars matching "$query"');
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
}
