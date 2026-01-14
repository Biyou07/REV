import 'dart:convert';
import 'package:http/http.dart' as http;
import 'cars_repository.dart';
import 'dart:io';
import '../../services/session_service.dart';
import '../../services/image_upload_service.dart';
import '../../../core/constants.dart';

/// Cars Repository Implementation
/// Handles all API communication with the backend for agency car management
/// Implements HTTP requests to /api/agency/cars endpoints
class CarsRepositoryImpl implements CarsRepository {
  final String baseUrl;

  CarsRepositoryImpl({this.baseUrl = AppConstants.agencyApiBaseUrl});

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

  /// GET /api/agency/cars
  /// Fetch all cars for the logged-in agency
  @override
  Future<List<Map<String, dynamic>>> getCars() async {
    try {
      final url = Uri.parse('$baseUrl/cars');
      print('🌐 GET CARS: $url');

      final response = await http.get(url, headers: _getHeaders());
      print('📨 Response: ${response.statusCode}');

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final cars = (data['cars'] as List)
            .map((car) => car as Map<String, dynamic>)
            .toList();
        print('✅ Fetched ${cars.length} cars');
        return cars;
      } else {
        final message = data['message'] ?? 'Failed to fetch cars';
        throw Exception(message);
      }
    } catch (e) {
      print('❌ GET CARS ERROR: $e');
      rethrow;
    }
  }

  /// GET /api/agency/cars/:id
  /// Fetch a specific car by ID
  @override
  Future<Map<String, dynamic>> getCarById(String carId) async {
    try {
      final url = Uri.parse('$baseUrl/cars/$carId');
      print('🌐 GET CAR BY ID: $url');

      final response = await http.get(url, headers: _getHeaders());
      print('📨 Response: ${response.statusCode}');

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final car = data['car'] as Map<String, dynamic>;
        print('✅ Car fetched: ${car['brand']} ${car['model']}');
        return car;
      } else {
        final message = data['message'] ?? 'Failed to fetch car';
        throw Exception(message);
      }
    } catch (e) {
      print('❌ GET CAR ERROR: $e');
      rethrow;
    }
  }

  /// POST /api/agency/cars
  /// Create a new car listing
  @override
  Future<Map<String, dynamic>> createCar(Map<String, dynamic> carData) async {
    try {
      final url = Uri.parse('$baseUrl/cars');
      print('🌐 CREATE CAR: $url');
      print('📦 Car data: $carData');

      final response = await http.post(
        url,
        headers: _getHeaders(),
        body: jsonEncode(carData),
      );
      print('📨 Response: ${response.statusCode}');

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 201 || response.statusCode == 200) {
        final car = data['car'] as Map<String, dynamic>;
        print('✅ Car created: ${car['brand']} ${car['model']}');
        return car;
      } else {
        final message = data['message'] ?? 'Failed to create car';
        throw Exception(message);
      }
    } catch (e) {
      print('❌ CREATE CAR ERROR: $e');
      rethrow;
    }
  }

  /// PUT /api/agency/cars/:id
  /// Update an existing car
  @override
  Future<Map<String, dynamic>> updateCar(
    String carId,
    Map<String, dynamic> carData,
  ) async {
    try {
      final url = Uri.parse('$baseUrl/cars/$carId');
      print('🌐 UPDATE CAR: $url');
      print('📦 Update data: $carData');

      final response = await http.put(
        url,
        headers: _getHeaders(),
        body: jsonEncode(carData),
      );
      print('📨 Response: ${response.statusCode}');

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final car = data['car'] as Map<String, dynamic>;
        print('✅ Car updated: ${car['brand']} ${car['model']}');
        return car;
      } else {
        final message = data['message'] ?? 'Failed to update car';
        throw Exception(message);
      }
    } catch (e) {
      print('❌ UPDATE CAR ERROR: $e');
      rethrow;
    }
  }

  /// DELETE /api/agency/cars/:id
  /// Delete a car from inventory
  @override
  Future<void> deleteCar(String carId) async {
    try {
      final url = Uri.parse('$baseUrl/cars/$carId');
      print('🌐 DELETE CAR: $url');

      final response = await http.delete(url, headers: _getHeaders());
      print('📨 Response: ${response.statusCode}');

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        print('✅ Car deleted successfully');
      } else {
        final message = data['message'] ?? 'Failed to delete car';
        throw Exception(message);
      }
    } catch (e) {
      print('❌ DELETE CAR ERROR: $e');
      rethrow;
    }
  }

  @override
  Future<void> uploadCarImages(String carId, List<dynamic> images) async {
    final uploadService = ImageUploadService(baseUrl: baseUrl);

    final List<File> newImages = [];
    final List<String> existingImages = [];

    for (var image in images) {
      if (image is File) {
        newImages.add(image);
      } else if (image is String) {
        existingImages.add(image);
      }
    }

    await uploadService.uploadCarImages(carId, newImages, existingImages);
  }
}
