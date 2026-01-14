import 'dart:convert';

/// Car Preview Model - lightweight model for home screen listings
class CarPreview {
  final String id;
  final String brand;
  final String model;
  final int year;
  final String category;
  final String? mainImage;
  final double price;
  final int numOfDays;
  final double avgRating;
  final int numReviews;
  final String agencyName;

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
    this.agencyName = 'Unknown Agency',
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
      id: row['id'].toString(),
      brand: row['brand'] as String,
      model: row['model'] as String,
      year: row['year'] as int,
      category: row['category'] as String,
      mainImage: row['main_image'] as String?,
      price: parsedPrice,
      numOfDays: parsedDays,
      avgRating: (row['average_rating'] as num?)?.toDouble() ?? 0.0,
      numReviews: row['reviews_count'] as int,
      agencyName: row['agency_name'] as String? ?? 'Unknown Agency',
    );
  }

  /// Factory constructor to create from API JSON response
  factory CarPreview.fromJson(Map<String, dynamic> json) {
    return CarPreview(
      id: json['id'] as String,
      brand: json['brand'] as String,
      model: json['model'] as String,
      year: (json['year'] as num?)?.toInt() ?? 0,
      category: json['category'] as String,
      mainImage: json['main_image'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      numOfDays: (json['numOfDays'] as num?)?.toInt() ?? 1,
      avgRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      numReviews: (json['reviews_count'] as num?)?.toInt() ?? 0,
      agencyName: json['agency_name'] as String? ?? 'Unknown Agency',
    );
  }
}

/// Car Details Model - full details from the database
class CarDetails {
  final String id;
  final String agencyId;
  final String mainImage;
  final List<String> images; // Multiple car images
  final String agencyName;
  final String? agencyEmail;
  final String? agencyPhone;
  final String? agencyAddress;
  final String category;
  final String? type;
  final String brand;
  final String model;
  final int? year;
  final String? transmission;
  final String? fuelType;
  final int? seats;
  final int? doors;
  final String? color;

  /// Parsed pricing fields
  final int numOfDays;
  final double price;
  final Map<String, double>?
      pricingTiers; // All pricing tiers from database (values normalized to double)

  final String? description;
  final double averageRating;
  final int reviewsCount;

  /// Location fields
  final List<String> availablePickupLocations;
  final List<String> availableReturnLocations;

  CarDetails({
    required this.id,
    required this.agencyId,
    required this.mainImage,
    this.images = const [],
    required this.agencyName,
    this.agencyEmail,
    this.agencyPhone,
    this.agencyAddress,
    required this.category,
    this.type,
    required this.brand,
    required this.model,
    this.year,
    this.transmission,
    this.fuelType,
    this.seats,
    this.doors,
    this.color,
    required this.numOfDays,
    required this.price,
    this.pricingTiers,
    this.description,
    required this.averageRating,
    required this.reviewsCount,
    this.availablePickupLocations = const [],
    this.availableReturnLocations = const [],
  });

  /// Get all images (main image + additional images)
  List<String> getAllImages() {
    final allImages = [mainImage];
    allImages.addAll(images.where((img) => img != mainImage));
    return allImages;
  }

  /// Factory constructor to create from a database row
  factory CarDetails.fromMap(Map<String, dynamic> row) {
    int numOfDays = 1;
    double price = 0.0;

    // Parse pricing JSON from database field
    final pricingJson = row['pricing_json'] as String?;
    if (pricingJson != null) {
      try {
        final pricingData = jsonDecode(pricingJson) as Map<String, dynamic>;
        numOfDays = (pricingData['numOfDays'] as num?)?.toInt() ?? 1;
        price = (pricingData['price'] as num?)?.toDouble() ?? 0.0;
      } catch (_) {
        numOfDays = 1;
        price = 0.0;
      }
    }

    // Parse images if available
    List<String> imagesList = [];
    final imagesJson = row['images'] as String?;
    if (imagesJson != null) {
      try {
        imagesList = List<String>.from(jsonDecode(imagesJson) as List<dynamic>);
      } catch (_) {
        imagesList = [];
      }
    }

    return CarDetails(
      id: row['id'].toString(),
      agencyId: row['agency_id'].toString(),
      mainImage: row['main_image'] as String? ?? '',
      images: imagesList,
      agencyName: row['agency_name'] as String? ?? 'Unknown Agency',
      category: row['category'] as String,
      type: row['type'] as String?,
      brand: row['brand'] as String,
      model: row['model'] as String,
      year: row['year'] as int?,
      transmission: row['transmission'] as String?,
      fuelType: row['fuel_type'] as String?,
      seats: row['seats'] as int?,
      doors: row['doors'] as int?,
      color: row['color'] as String?,
      numOfDays: numOfDays,
      price: price,
      description: row['description'] as String?,
      averageRating: (row['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: row['reviews_count'] as int? ?? 0,
    );
  }

  /// Factory constructor to create from API JSON response
  factory CarDetails.fromJson(Map<String, dynamic> json) {
    // Parse location arrays from JSONB
    List<String> pickupLocations = [];
    List<String> returnLocations = [];

    if (json['available_pickup_locations'] != null) {
      pickupLocations = (json['available_pickup_locations'] as List<dynamic>)
          .map((e) => e.toString())
          .toList();
    }

    if (json['available_return_locations'] != null) {
      returnLocations = (json['available_return_locations'] as List<dynamic>)
          .map((e) => e.toString())
          .toList();
    }

    // Parse images if available
    List<String> imagesList = [];
    if (json['images'] != null) {
      try {
        imagesList = List<String>.from(json['images'] as List<dynamic>);
      } catch (_) {
        imagesList = [];
      }
    }

    return CarDetails(
      id: json['id'] as String,
      agencyId: json['agency_id'] as String,
      mainImage: json['main_image'] as String? ?? '',
      images: imagesList,
      agencyName: json['agency_name'] as String? ?? 'Unknown Agency',
      agencyEmail: json['agency_email'] as String?,
      agencyPhone: json['agency_phone'] as String?,
      agencyAddress: json['agency_address'] as String?,
      category: json['category'] as String,
      type: json['type'] as String?,
      brand: json['brand'] as String,
      model: json['model'] as String,
      year: (json['year'] as num?)?.toInt(),
      transmission: json['transmission'] as String?,
      fuelType: json['fuel_type'] as String?,
      seats: (json['seats'] as num?)?.toInt(),
      doors: (json['doors'] as num?)?.toInt(),
      color: json['color'] as String?,
      numOfDays: (json['numOfDays'] as num?)?.toInt() ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      pricingTiers: () {
        if (json['pricing_tiers'] == null) return null;
        try {
          final raw = json['pricing_tiers'] as Map<String, dynamic>;
          final Map<String, double> parsed = {};
          raw.forEach((key, value) {
            if (value is num) {
              parsed[key] = value.toDouble();
            } else if (value is String) {
              final d = double.tryParse(value);
              if (d != null) parsed[key] = d;
            } else {
              final s = value?.toString();
              if (s != null) {
                final d = double.tryParse(s);
                if (d != null) parsed[key] = d;
              }
            }
          });
          return parsed;
        } catch (_) {
          return null;
        }
      }(),
      description: json['description'] as String?,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      availablePickupLocations: pickupLocations,
      availableReturnLocations: returnLocations,
    );
  }
}
