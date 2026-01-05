import 'package:flutter/material.dart';

enum RentalStatus { active, completed, cancelled }

class Rental {
  final int id;
  final int userId;
  final int carId;
  final String title;
  final RentalStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final String pickupLocation;
  final String dropoffLocation;
  final double price;
  final String imageAsset;
  final String provider;
  final double rating;

  Rental({
    required this.id,
    required this.userId,
    required this.carId,
    required this.title,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.price,
    required this.imageAsset,
    required this.provider,
    required this.rating,
  });

  /// Factory constructor to create from database row
  factory Rental.fromMap(Map<String, dynamic> row) {
    return Rental(
      id: row['id'] as int,
      userId: row['customer_id'] as int,
      carId: row['car_id'] as int,
      title: '${row['brand']} ${row['model']} ${row['year'] ?? ''}',
      startDate: DateTime.parse(row['start_date'] as String),
      endDate: DateTime.parse(row['end_date'] as String),
      price: (row['total_price'] as num).toDouble(),
      status: _parseStatus(row['status'] as String?),
      imageAsset: row['main_image'] as String? ?? '',
      provider: row['agency_name'] as String? ?? 'Unknown Provider',
      rating: (row['average_rating'] as num?)?.toDouble() ?? 0.0,
      // Default values for pickup/dropoff - can be enhanced later
      pickupLocation: 'Pickup Location',
      dropoffLocation: 'Dropoff Location',
    );
  }

  /// Parse status string to enum
  static RentalStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'active':
        return RentalStatus.active;
      case 'completed':
        return RentalStatus.completed;
      case 'cancelled':
        return RentalStatus.cancelled;
      default:
        return RentalStatus.active;
    }
  }

  /// Convert status enum to string
  static String statusToString(RentalStatus status) {
    switch (status) {
      case RentalStatus.active:
        return 'active';
      case RentalStatus.completed:
        return 'completed';
      case RentalStatus.cancelled:
        return 'cancelled';
    }
  }

  String get statusText {
    switch (status) {
      case RentalStatus.active:
        return 'Active';
      case RentalStatus.completed:
        return 'Completed';
      case RentalStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get statusColor {
    switch (status) {
      case RentalStatus.active:
        return const Color(0xFF2ECC71); // Green
      case RentalStatus.completed:
        return const Color(0xFF95A5A6); // Gray
      case RentalStatus.cancelled:
        return const Color(0xFFE74C3C); // Red
    }
  }
}
