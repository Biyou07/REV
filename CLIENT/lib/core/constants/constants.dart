import 'package:flutter/material.dart';

/// Centralized color tokens pulled from the Figma palette.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF7342CA);
  static const Color primaryLight = Color(0xFF9F7EDB);

  static const Color background = Colors.white;
  static const Color surface = Color(0xFF151515);
  static const Color navbarBackground =
      Color(0xFF1E1E1E); // Dark gray for navbar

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

/// App-wide constants including API configuration
class AppConstants {
  AppConstants._();

  // ==========================================
  // BACKEND API CONFIGURATION
  // ==========================================
  // Change this value to switch between localhost (simulator) and Mac IP (physical device)
  // For iOS Simulator: use 'http://localhost:3000'
  // For physical iPhone on same WiFi: use 'http://192.168.1.4:3000' (your Mac's IP)
  // To find your Mac's IP: run `ifconfig | grep "inet " | grep -v 127.0.0.1`
  static const String backendBaseUrl = 'http://192.168.1.4:3000';

  // API endpoint prefixes
  static const String clientApiPrefix = '/api/client';
  static const String agencyApiPrefix = '/api/agency';

  // Full API base URLs (const for use in default parameters)
  static const String clientApiBaseUrl = '$backendBaseUrl$clientApiPrefix';
  static const String agencyApiBaseUrl = '$backendBaseUrl$agencyApiPrefix';
}
