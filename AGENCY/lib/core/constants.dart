import 'package:flutter/material.dart';

/// Centralized color tokens for the agency app
class AppColors {
  AppColors._();

  // Primary colors
  static const Color primary = Color(0xFF7A3BE6);
  static const Color primaryLight = Color(0xFF9F7EDB);

  // Dark mode colors (default)
  static const Color backgroundDark = Color(0xFF0B0B0D);
  static const Color surfaceDark = Color(0xFF121216);
  static const Color surfaceVariantDark = Color(0xFF1E1E1E);
  static const Color textPrimaryDark = Colors.white;
  static const Color textSecondaryDark = Color(0xFFB0B0B0);

  // Light mode colors
  static const Color backgroundLight = Colors.white;
  static const Color surfaceLight = Color(0xFFF5F5F5);
  static const Color surfaceVariantLight = Color(0xFFE8E8E8);
  static const Color textPrimaryLight = Color(0xFF1A1A1A);
  static const Color textSecondaryLight = Color(0xFF666666);

  // Common colors
  static const Color error = Color(0xFFE74C3C);
  static const Color navbarBackground = Color(0xFF1E1E1E);
  static const Color textOnPrimary = Colors.white;

  static const Color pureBlack = Colors.black;
  static const Color pureWhite = Colors.white;

  // Default mode colors (dark mode by default)
  static const Color background = backgroundDark;
  static const Color surface = surfaceDark;
  static const Color surfaceVariant = surfaceVariantDark;
  static const Color textPrimary = textPrimaryDark;
  static const Color textSecondary = textSecondaryDark;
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
