import 'dart:convert';

/// Car Preview Model - lightweight model for home screen listings
class CarPreview {
  final int id;
  final String brand;
  final String model;
  final int year;
  final String category;
  final String? mainImage;
  final double price;
  final int numOfDays;
  final double avgRating;
  final int numReviews;

  CarPreview({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.category,
    this.mainImage,
    required this.price,
    required this.numOfDays,
    required this.avgRating,
    required this.numReviews,
  });

  /// Factory constructor to create from a database row
  factory CarPreview.fromMap(Map<String, dynamic> row) {
    double parsedPrice = 0.0;
    int parsedDays = 1;

    // Extract JSON from database field
    final pricingJson = row['pricing_json'] as String?;
    if (pricingJson != null) {
      try {
        final pricingData = jsonDecode(pricingJson);

        parsedPrice = (pricingData['price'] as num?)?.toDouble() ?? 0.0;
        parsedDays = (pricingData['numOfDays'] as num?)?.toInt() ?? 1;
      } catch (_) {
        parsedPrice = 0.0;
        parsedDays = 1;
      }
    }

    return CarPreview(
      id: row['id'] as int,
      brand: row['brand'] as String,
      model: row['model'] as String,
      year: row['year'] as int,
      category: row['category'] as String,
      mainImage: row['main_image'] as String?,
      price: parsedPrice,        // ✔ parsed from JSON
      numOfDays: parsedDays,     // ✔ parsed from JSON
      avgRating: (row['average_rating'] as num?)?.toDouble() ?? 0.0,
      numReviews: row['reviews_count'] as int,
    );
  }
}