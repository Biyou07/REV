import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/session_service.dart';

class Review {
  final String id;
  final String rentalId;
  final String carId;
  final String userId;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final DateTime updatedAt;

  Review({
    required this.id,
    required this.rentalId,
    required this.carId,
    required this.userId,
    required this.rating,
    this.comment,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      rentalId: json['rental_id'] as String,
      carId: json['car_id'] as String,
      userId: json['user_id'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

class ReviewsRepositoryApi {
  static const String baseUrl = 'http://localhost:3000/api/client';

  /// Submit a review for a completed rental
  Future<void> submitReview({
    required String rentalId,
    required String carId,
    required int rating,
    String? comment,
  }) async {
    final token = SessionService.getToken();

    if (token == null) {
      throw Exception('User not authenticated');
    }

    final url = Uri.parse('$baseUrl/reviews');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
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

  /// Check if user has already reviewed a rental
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

  /// Get all reviews for a specific car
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

  /// Get user's review for a rental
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

  /// Update an existing review
  Future<void> updateReview({
    required String reviewId,
    required int rating,
    String? comment,
  }) async {
    final token = SessionService.getToken();

    if (token == null) {
      throw Exception('User not authenticated');
    }

    final url = Uri.parse('$baseUrl/reviews/$reviewId');

    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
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
