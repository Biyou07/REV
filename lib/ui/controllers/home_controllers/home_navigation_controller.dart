import 'package:flutter/material.dart';
import '../../../Bloc/home_state/home_data_cubit.dart';
import '../../../../domain/entities/rental.dart';
import '../../../routes/app_routes.dart';

class HomeNavigationController {
  static void navigateToCarDetails(
      BuildContext context, HomeDataCubit cubit, Map<String, dynamic> car) {
    final rentalData = cubit.createRentalDataFromCar(car);

    final rental = Rental(
      id: rentalData['id'] as String,
      title: rentalData['title'] as String,
      status: RentalStatus.active,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 3)),
      pickupLocation: 'Downtown',
      dropoffLocation: 'Airport',
      price: rentalData['price'] as double,
      imageAsset: rentalData['imageAsset'] as String,
      provider: rentalData['provider'] as String,
      rating: rentalData['rating'] as double,
    );

    Navigator.of(context).pushNamed(AppRoutes.carDetails, arguments: rental);
  }
}
