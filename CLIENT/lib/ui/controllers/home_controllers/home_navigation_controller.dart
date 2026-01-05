import 'package:flutter/material.dart';
import '../../../routes/app_routes.dart';
import '../../../data/models/car_model.dart';

class HomeNavigationController {
  static void navigateToCarDetails(
      BuildContext context, CarPreview car) {
    // Pass car ID as integer to the route
    Navigator.of(context).pushNamed(
      AppRoutes.carDetails,
      arguments: car.id, // Pass the car ID directly
    );
  }
}
