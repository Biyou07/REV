import 'package:flutter/material.dart';
import '../../../../core/constants.dart';

class CarStatusBadge extends StatelessWidget {
  final String status;
  final bool isLarge;

  const CarStatusBadge({
    super.key,
    required this.status,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = getColor(status);
    
    // If large (for detail view), style differently or just size?
    // Based on CarViewScreen implementation:
    if (isLarge) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color,
            width: 1.5,
          ),
        ),
        child: Text(
          status,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    // Default (Card view)
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        status,
        style: const TextStyle(
          color: AppColors.pureWhite,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static Color getColor(String status) {
    switch (status) {
      case 'Available':
        return AppColors.success;
      case 'Rented':
        return AppColors.warning;
      case 'Maintenance':
        return AppColors.error;
      case 'Reserved':
        return AppColors.info;
      default:
        return AppColors.textSecondary;
    }
  }
}
