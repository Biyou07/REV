import 'package:flutter/material.dart';
import '../../../../core/constants/constants.dart';
import '../../../data/models/car_model.dart';
import 'home_navigation_controller.dart';

class HomeCarCardController {
  static Widget buildCarCard(
      BuildContext context, CarPreview car) {
    return InkWell(
      onTap: () =>
          HomeNavigationController.navigateToCarDetails(context, car),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 220,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: AppColors.pureBlack,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.navbarBackground.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Car Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: car.mainImage != null
                  ? Image.network(
                      car.mainImage!,
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 140,
                  color: AppColors.navbarBackground,
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_not_supported,
                      color: Colors.white54),
                ),
                    )
                  : Container(
                      height: 140,
                      color: AppColors.navbarBackground,
                      alignment: Alignment.center,
                      child: const Icon(Icons.image_not_supported,
                          color: Colors.white54),
              ),
            ),
            // Car Details
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${car.brand} ${car.model} ${car.year}',
                    style: const TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${car.price.toStringAsFixed(0)} DA for ${car.numOfDays} ${car.numOfDays == 1 ? "day" : "days"}',
                    style: TextStyle(
                      color: AppColors.pureWhite.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        car.avgRating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.star,
                        color: AppColors.primary,
                        size: 16,
                      ),
                      if (car.numReviews > 0) ...[
                        const SizedBox(width: 4),
                        Text(
                          '(${car.numReviews})',
                          style: TextStyle(
                            color: AppColors.pureWhite.withOpacity(0.6),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
