import 'dart:convert';
import 'package:http/http.dart' as http;
import 'reviews_repository.dart';
import '../../../core/constants.dart';

/// Reviews Repository Implementation
/// Handles all API communication with the backend for review operations
class ReviewsRepositoryImpl implements ReviewsRepository {
  final String baseUrl;

  ReviewsRepositoryImpl({this.baseUrl = AppConstants.clientApiBaseUrl});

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
}
