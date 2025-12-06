import 'package:flutter/material.dart';
import '../../../routes/app_routes.dart';
import '../../../data/models/car_model.dart';

class HomeNavigationController {
  static void navigateToCarDetails(
      BuildContext context, CarPreview car) {
    Navigator.of(context).pushNamed(
      AppRoutes.carDetails,
      arguments: car.id,
    );
  }
}
