import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/session_service.dart';
import '../../../core/constants/constants.dart';
import 'reviews_repository.dart';

/// Reviews Repository Implementation
/// Handles all API communication with the backend for review operations
class ReviewsRepositoryImpl implements ReviewsRepository {
  final String baseUrl;

  ReviewsRepositoryImpl({this.baseUrl = AppConstants.clientApiBaseUrl});

  /// Get authorization header with JWT token
  Map<String, String> get _authHeaders {
    final token = SessionService.getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<void> submitReview({
    required String rentalId,
    required String carId,
    required int rating,
    String? comment,
  }) async {
    final url = Uri.parse('$baseUrl/reviews');

    final response = await http.post(
      url,
      headers: _authHeaders,
      body: jsonEncode({
        'rentalId': rentalId,
        'carId': carId,
        'rating': rating,
        'comment': comment,
      }),
    );

    if (response.statusCode == 409) {
      throw Exception('You have already reviewed this rental');
    }

    if (response.statusCode != 201) {
      throw Exception('Failed to submit review: ${response.body}');
    }
  }

  @override
  Future<bool> hasReviewed(String rentalId) async {
    final token = SessionService.getToken();

    if (token == null) {
      return false;
    }

    final url = Uri.parse('$baseUrl/reviews/check/$rentalId');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['hasReviewed'] ?? false;
    }

    return false;
  }

  @override
  Future<List<dynamic>> getCarReviews(String carId) async {
    try {
      final url = Uri.parse('$baseUrl/reviews/car/$carId');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data as List<dynamic>;
      }

      return [];
    } catch (e) {
      print('Error fetching car reviews: $e');
      return [];
    }
  }

  @override
  Future<Review?> getUserReview(String rentalId) async {
    final token = SessionService.getToken();

    if (token == null) {
      return null;
    }

    final url = Uri.parse('$baseUrl/reviews/rental/$rentalId');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data != null) {
        return Review.fromJson(data);
      }
    }

    return null;
  }

  @override
  Future<void> updateReview({
    required String reviewId,
    required int rating,
    String? comment,
  }) async {
    final url = Uri.parse('$baseUrl/reviews/$reviewId');

    final response = await http.put(
      url,
      headers: _authHeaders,
      body: jsonEncode({
        'rating': rating,
        'comment': comment,
      }),
    );

    if (response.statusCode == 404) {
      throw Exception('Review not found');
    }

    if (response.statusCode != 200) {
      throw Exception('Failed to update review: ${response.body}');
    }
  }
}
