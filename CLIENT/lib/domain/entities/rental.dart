import 'package:flutter/material.dart';

enum RentalStatus {
  pendingApproval,
  rejected,
  reserved,
  rented,
  completed,
  cancelled,
  overdue
}

class Rental {
  final String id;
  final String userId;
  final String carId;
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

  final String? agencyAddress;
  final String? agencyPhone;
  final String? agencyEmail;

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
    this.agencyAddress,
    this.agencyPhone,
    this.agencyEmail,
  });

  /// Factory constructor to create from database row
  factory Rental.fromMap(Map<String, dynamic> row) {
    double _parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return Rental(
      id: row['id'] as String,
      userId: row['customer_id'] as String,
      carId: row['car_id'] as String,
      title: '${row['brand']} ${row['model']} ${row['year'] ?? ''}',
      startDate: DateTime.parse(row['start_date'] as String),
      endDate: DateTime.parse(row['end_date'] as String),
      price: _parseDouble(row['total_price']),
      status: _parseStatus(row['status'] as String?),
      imageAsset: row['main_image'] as String? ?? '',
      provider: row['agency_name'] as String? ?? 'Unknown Provider',
      agencyAddress: row['agency_address'] as String?,
      agencyPhone: row['agency_phone'] as String?,
      agencyEmail: row['agency_email'] as String?,
      rating: _parseDouble(row['average_rating']),
      pickupLocation: row['pickup_location'] as String? ?? 'Not specified',
      dropoffLocation: row['return_location'] as String? ?? 'Not specified',
    );
  }

  /// Parse status string to enum
  static RentalStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending_approval':
        return RentalStatus.pendingApproval;
      case 'rejected':
        return RentalStatus.rejected;
      case 'reserved':
        return RentalStatus.reserved;
      case 'rented':
        return RentalStatus.rented;
      case 'completed':
        return RentalStatus.completed;
      case 'cancelled':
        return RentalStatus.cancelled;
      case 'overdue':
        return RentalStatus.overdue;
      default:
        return RentalStatus.pendingApproval;
    }
  }

  /// Convert status enum to string
  static String statusToString(RentalStatus status) {
    switch (status) {
      case RentalStatus.pendingApproval:
        return 'pending_approval';
      case RentalStatus.rejected:
        return 'rejected';
      case RentalStatus.reserved:
        return 'reserved';
      case RentalStatus.rented:
        return 'rented';
      case RentalStatus.completed:
        return 'completed';
      case RentalStatus.cancelled:
        return 'cancelled';
      case RentalStatus.overdue:
        return 'overdue';
    }
  }

  String get statusText {
    switch (status) {
      case RentalStatus.pendingApproval:
        return 'Pending Approval';
      case RentalStatus.rejected:
        return 'Rejected';
      case RentalStatus.reserved:
        return 'Reserved';
      case RentalStatus.rented:
        return 'Rented';
      case RentalStatus.completed:
        return 'Completed';
      case RentalStatus.cancelled:
        return 'Cancelled';
      case RentalStatus.overdue:
        return 'Overdue';
    }
  }

  Color? get statusColor {
    switch (status) {
      case RentalStatus.pendingApproval:
        return const Color(0xFFF39C12); // Orange - awaiting approval
      case RentalStatus.rejected:
        return const Color(0xFFE74C3C); // Red - rejected
      case RentalStatus.reserved:
        return const Color(0xFF3498DB); // Blue - reserved
      case RentalStatus.rented:
        return const Color(0xFF2ECC71); // Green - active rental
      case RentalStatus.completed:
        return const Color(0xFF95A5A6); // Gray - finished
      case RentalStatus.cancelled:
        return const Color(0xFFE74C3C); // Red - cancelled
      case RentalStatus.overdue:
        return const Color(0xFF8E44AD); // Purple - overdue
    }
  }
}
