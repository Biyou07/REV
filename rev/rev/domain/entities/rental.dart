import 'package:flutter/material.dart';

enum RentalStatus { active, completed, cancelled }

class Rental {
  final String id;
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

