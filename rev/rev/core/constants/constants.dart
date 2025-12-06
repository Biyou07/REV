import 'package:flutter/material.dart';

/// Centralized color tokens pulled from the Figma palette.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF7342CA);
  static const Color primaryLight = Color(0xFF9F7EDB);

  static const Color background = Colors.white;
  static const Color surface = Color(0xFF151515);
  static const Color navbarBackground = Color(0xFF1E1E1E); // Dark gray for navbar
  
  static const Color textPrimary = Color(0xFF151515);
  static const Color textOnPrimary = Colors.white;

  static const Color pureBlack = Colors.black;
  static const Color pureWhite = Colors.white;
}

class AppGradients {
  AppGradients._();

  static const LinearGradient splash = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[
      AppColors.primary,
      AppColors.primaryLight,
      AppColors.primary,
    ],
    stops: <double>[0.0, 0.5, 1],
  );
}
