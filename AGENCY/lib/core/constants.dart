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
  static const Color success = Color(0xFF2ECC71); // Available
  static const Color warning = Color(0xFFF39C12); // Rented (Orange)
  static const Color info = Color(0xFF3498DB);    // Reserved (Blue)
  
  static const Color navbarBackground = Color(0xFF1E1E1E);
  static const Color textOnPrimary = Colors.white;

  static const Color pureBlack = Colors.black;
  static const Color pureWhite = Colors.white;

  // Default mode colors (dark mode by default alias)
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

  static LinearGradient backgroundOverlay(BuildContext context) {
      return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Theme.of(context).colorScheme.primary.withOpacity(0.15),
        Theme.of(context).colorScheme.background,
      ],
      stops: const [0.0, 0.3],
    );
  }

  static const LinearGradient welcomeOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0x26000000), Color(0x8C000000)],
    stops: [0.5, 0.75, 1.0],
  );
}

class AppShadows {
  AppShadows._();

  static BoxShadow card(BuildContext context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return BoxShadow(
        color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
        blurRadius: 15,
        offset: const Offset(0, 5),
      );
  }
  
  static BoxShadow glow(Color color) {
    return BoxShadow(
      color: color.withOpacity(0.4),
      blurRadius: 20,
      spreadRadius: 5,
    );
  }
}

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle header = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle title = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: Colors.grey,
  );
  
  static const TextStyle statValue = TextStyle(
    fontSize: 24, 
    fontWeight: FontWeight.bold
  );
}
