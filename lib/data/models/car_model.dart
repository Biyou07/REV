import 'dart:convert';

/// Car Preview Model - lightweight model for home screen listings
class CarPreview {
  final int id;
  final String brand;
  final String model;
  final int year;
  final String category;
  final String? mainImage;
  final double pricing;
  final double avgRating;
  final int numReviews;

  CarPreview({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.category,
    this.mainImage,
    required this.pricing,
    required this.avgRating,
    required this.numReviews,
  });

  /// Factory constructor to create from a database row
  factory CarPreview.fromMap(Map<String, dynamic> row) {
    return CarPreview(
      id: row['id'] as int,
      brand: row['brand'] as String,
      model: row['model'] as String,
      year: row['year'] as int,
      category: row['category'] as String,
      mainImage: row['main_image'] as String?,
      pricing: (row['pricing_json'] as num).toDouble(),
      avgRating: (row['average_rating'] as num?)?.toDouble() ?? 0.0,
      numReviews: row['reviews_count'] as int,
    );
  }
}

/// Car Model
class CarModel {
  final int? id;
  final int agencyId;
  final String category; // Changed from categoryId to category (enum/VARCHAR)
  final String? type; // Car type: sedan, hatchback, suv, etc.
  final String brand;
  final String model;
  final int? year;
  final String? transmission;
  final String? fuelType;
  final int? seats;
  final int? doors;
  final String? color;
  final String? licensePlate;
  final String pricingJson; // JSON string for pricing
  final String availabilityStatus;
  final String? description;
  final double averageRating;
  final int reviewsCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CarModel({
    this.id,
    required this.agencyId,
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
    this.licensePlate,
    required this.pricingJson,
    this.availabilityStatus = 'available',
    this.description,
    this.averageRating = 0.0,
    this.reviewsCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  /// Convert from Map (database row)
  factory CarModel.fromMap(Map<String, dynamic> map) {
    return CarModel(
      id: map['id'] as int?,
      agencyId: map['agency_id'] as int,
      category: map['category'] as String,
      type: map['type'] as String?,
      brand: map['brand'] as String,
      model: map['model'] as String,
      year: map['year'] as int?,
      transmission: map['transmission'] as String?,
      fuelType: map['fuel_type'] as String?,
      seats: map['seats'] as int?,
      doors: map['doors'] as int?,
      color: map['color'] as String?,
      licensePlate: map['license_plate'] as String?,
      pricingJson: map['pricing_json'] as String,
      availabilityStatus: map['availability_status'] as String? ?? 'available',
      description: map['description'] as String?,
      averageRating: (map['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: map['reviews_count'] as int? ?? 0,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  /// Convert to Map (for database insertion)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'agency_id': agencyId,
      'category': category,
      if (type != null) 'type': type,
      'brand': brand,
      'model': model,
      if (year != null) 'year': year,
      if (transmission != null) 'transmission': transmission,
      if (fuelType != null) 'fuel_type': fuelType,
      if (seats != null) 'seats': seats,
      if (doors != null) 'doors': doors,
      if (color != null) 'color': color,
      if (licensePlate != null) 'license_plate': licensePlate,
      'pricing_json': pricingJson,
      'availability_status': availabilityStatus,
      if (description != null) 'description': description,
      'average_rating': averageRating,
      'reviews_count': reviewsCount,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  CarModel copyWith({
    int? id,
    int? agencyId,
    String? category,
    String? type,
    String? brand,
    String? model,
    int? year,
    String? transmission,
    String? fuelType,
    int? seats,
    int? doors,
    String? color,
    String? licensePlate,
    String? pricingJson,
    String? availabilityStatus,
    String? description,
    double? averageRating,
    int? reviewsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CarModel(
      id: id ?? this.id,
      agencyId: agencyId ?? this.agencyId,
      category: category ?? this.category,
      type: type ?? this.type,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      transmission: transmission ?? this.transmission,
      fuelType: fuelType ?? this.fuelType,
      seats: seats ?? this.seats,
      doors: doors ?? this.doors,
      color: color ?? this.color,
      licensePlate: licensePlate ?? this.licensePlate,
      pricingJson: pricingJson ?? this.pricingJson,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      description: description ?? this.description,
      averageRating: averageRating ?? this.averageRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

