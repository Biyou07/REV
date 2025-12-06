import 'package:flutter/material.dart';
import '../../../../domain/entities/rental.dart';
import '../../../routes/app_routes.dart';
import '../../../data/models/car_model.dart';

class HomeNavigationController {
  static void navigateToCarDetails(
      BuildContext context, CarPreview car) {
    final rental = Rental(
      id: car.id.toString(),
      title: '${car.brand} ${car.model} ${car.year}',
      status: RentalStatus.active,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 3)),
      pickupLocation: 'Downtown',
      dropoffLocation: 'Airport',
      price: car.pricing,
      imageAsset: car.mainImage ?? '',
      provider: 'Provider',
      rating: car.avgRating,
    );

    Navigator.of(context).pushNamed(AppRoutes.carDetails, arguments: rental);
  }
}
