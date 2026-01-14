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

  // Semantic colors
  static const Color error = Color(0xFFE74C3C);
  static const Color success = Color(0xFF27AE60);
  static const Color warning = Color(0xFFF39C12);
  static const Color info = Color(0xFF3498DB);

  // Status colors (Agency App)
  static const Color statusAvailable = Color(0xFF2ECC71);
  static const Color statusRented = Color(0xFFE67E22);
  static const Color statusReserved = Color(0xFF3498DB);
  static const Color statusPending = Color(0xFFF1C40F);
  static const Color statusRejected = Color(0xFFE74C3C);
  static const Color statusOverdue = Color(0xFFC0392B);
  static const Color statusCancelled = Color(0xFF95A5A6);
  static const Color statusCompleted = Color(0xFF27AE60);

  // Common colors
  static const Color navbarBackground = Color(0xFF1E1E1E);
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

  static const LinearGradient backgroundOverlay = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      AppColors.primary,
      AppColors.primaryLight,
    ],
  );

  static const LinearGradient welcomeOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[
      Colors.transparent,
      AppColors.backgroundDark,
    ],
  );
}

class AppShadows {
  AppShadows._();

  static List<BoxShadow> card = [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> glow = [
    BoxShadow(
      color: AppColors.primary.withOpacity(0.3),
      blurRadius: 20,
      offset: const Offset(0, 0),
    ),
  ];
}

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle heading1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontSize: 16,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 14,
  );

  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
}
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

  // Legacy support - use agencyApiBaseUrl instead
  @Deprecated('Use agencyApiBaseUrl instead')
  static const String baseUrl = agencyApiBaseUrl;
}
