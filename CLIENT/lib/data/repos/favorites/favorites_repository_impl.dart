import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../../models/car_model.dart';
import '../../services/session_service.dart';
import 'favorites_repository.dart';

/// Favorites Repository Implementation
/// Handles all API communication with the backend for favorites operations
class FavoritesRepositoryImpl implements FavoritesRepository {
  final String baseUrl;
  final SessionService sessionService;

  FavoritesRepositoryImpl({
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
  Future<void> addFavorite(int userId, String carId) async {
    print('\n═══════════════════════════════════════');
    print('🔵 FAVORITES: ADD FAVORITE');
    print('═══════════════════════════════════════');
    print('📝 Car ID: $carId');
    print('👤 User ID: $userId');

    try {
      final url = Uri.parse('$baseUrl/api/client/favorites');
      final requestBody = {'car_id': carId};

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
        print('✅ SUCCESS: Favorite added!');
        print('═══════════════════════════════════════\n');
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(error['message'] ?? 'Failed to add favorite');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  @override
  Future<void> removeFavorite(int userId, String carId) async {
    print('\n═══════════════════════════════════════');
    print('🗑️  FAVORITES: REMOVE FAVORITE');
    print('═══════════════════════════════════════');
    print('📝 Car ID: $carId');
    print('👤 User ID: $userId');

    try {
      final url = Uri.parse('$baseUrl/api/client/favorites/$carId');
      print('🌐 Request URL: $url');

      final response = await http.delete(url, headers: _authHeaders);

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ SUCCESS: Favorite removed!');
        print('═══════════════════════════════════════\n');
      } else {
        final error = jsonDecode(response.body);
        developer.log('❌ FAVORITES API: Failed - ${error['message']}',
            name: 'FavoritesAPI');
        throw Exception(error['message'] ?? 'Failed to remove favorite');
      }
    } catch (e) {
      developer.log('❌ FAVORITES API: Error - $e', name: 'FavoritesAPI');
      rethrow;
    }
  }

  @override
  Future<List<CarPreview>> getFavorites(int userId) async {
    print('\n═══════════════════════════════════════');
    print('📋 FAVORITES: GET ALL FAVORITES');
    print('═══════════════════════════════════════');
    print('👤 User ID: $userId');

    try {
      final url = Uri.parse('$baseUrl/api/client/favorites');
      print('🌐 Request URL: $url');

      final response = await http.get(url, headers: _authHeaders);

      developer.log('📡 FAVORITES API: Response status: ${response.statusCode}',
          name: 'FavoritesAPI');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        developer.log('📦 FAVORITES API: Response data: $data',
            name: 'FavoritesAPI');

        final List<dynamic> favoritesData =
            (data['favorites'] ?? []) as List<dynamic>;

        developer.log(
            '✅ FAVORITES API: Loaded ${favoritesData.length} favorites',
            name: 'FavoritesAPI');

        // Convert backend favorites to CarPreview objects
        return favoritesData.map((item) {
          return CarPreview.fromJson({
            'id': item['id'],
            'brand': item['brand'] ?? '',
            'model': item['model'] ?? '',
            'year': item['year'] ?? 2024,
            'category': item['category'] ?? '',
            'main_image': item['main_image'],
            'numOfDays': item['numOfDays'] ?? 1,
            'price': item['price'] ?? 0.0,
            'average_rating': item['average_rating'] ?? 0.0,
            'reviews_count': item['reviews_count'] ?? 0,
          });
        }).toList();
      } else {
        final error = jsonDecode(response.body);
        developer.log('❌ FAVORITES API: Failed - ${error['message']}',
            name: 'FavoritesAPI');
        throw Exception(error['message'] ?? 'Failed to load favorites');
      }
    } catch (e) {
      developer.log('❌ FAVORITES API: Error - $e', name: 'FavoritesAPI');
      rethrow;
    }
  }

  @override
  Future<bool> isFavorite(int userId, String carId) async {
    developer.log('🔵 FAVORITES API: Checking if favorite - carId: $carId',
        name: 'FavoritesAPI');

    try {
      final url = Uri.parse('$baseUrl/api/client/favorites/check/$carId');
      final response = await http.get(url, headers: _authHeaders);

      developer.log('📡 FAVORITES API: Response status: ${response.statusCode}',
          name: 'FavoritesAPI');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final isFav = (data['isFavorite'] ?? false) as bool;
        developer.log('✅ FAVORITES API: Is favorite: $isFav',
            name: 'FavoritesAPI');
        return isFav;
      } else {
        developer.log('⚠️ FAVORITES API: Failed to check, defaulting to false',
            name: 'FavoritesAPI');
        return false;
      }
    } catch (e) {
      developer.log('❌ FAVORITES API: Error - $e, defaulting to false',
          name: 'FavoritesAPI');
      return false;
    }
  }

  @override
  Future<void> clearFavorites(int userId) async {
    developer.log('🔵 FAVORITES API: Clearing all favorites',
        name: 'FavoritesAPI');

    try {
      // Load all favorites first, then remove them one by one
      final favorites = await getFavorites(userId);

      for (var favorite in favorites) {
        await removeFavorite(userId, favorite.id);
      }

      developer.log('✅ FAVORITES API: All favorites cleared',
          name: 'FavoritesAPI');
    } catch (e) {
      developer.log('❌ FAVORITES API: Error clearing favorites - $e',
          name: 'FavoritesAPI');
      rethrow;
    }
  }

  @override
  Future<int> getFavoritesCount(int userId) async {
    developer.log('🔵 FAVORITES API: Getting favorites count',
        name: 'FavoritesAPI');

    try {
      final favorites = await getFavorites(userId);
      developer.log('✅ FAVORITES API: Count: ${favorites.length}',
          name: 'FavoritesAPI');
      return favorites.length;
    } catch (e) {
      developer.log('❌ FAVORITES API: Error getting count - $e',
          name: 'FavoritesAPI');
      return 0;
    }
  }
}
