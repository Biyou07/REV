import 'package:flutter/material.dart';
import '../ui/screens/welcome/welcome_screen.dart';
import '../ui/screens/welcome/splash_screen.dart';
import '../ui/screens/auth/signup_screen.dart';
import '../ui/screens/auth/login_screen.dart';
import '../ui/screens/cars_managment/car_managment_screen.dart';
import '../ui/screens/cars_managment/car_view_screen.dart';
import '../ui/screens/cars_managment/car_edit_screen.dart';
import '../ui/screens/cars_managment/car_add_screen.dart';
import '../ui/screens/requests/rental_requests.dart';
import '../ui/screens/requests/request_view_screen.dart';
import '../ui/screens/profile/profile_screen.dart';
import '../entities/rental_request.dart';

/// Centralized route configuration class for agency app
class AppRoutes {
  // Route names
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String carView = '/car-view';
  static const String carEdit = '/car-edit';
  static const String carAdd = '/car-add';
  static const String requests = '/requests';
  static const String requestView = '/request-view';

  /// Route generator function that handles all navigation
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreenWrapper(),
          settings: settings,
        );

      case welcome:
        return MaterialPageRoute(
          builder: (_) => const WelcomeScreenWrapper(),
          settings: settings,
        );

      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );

      case signup:
        return MaterialPageRoute(
          builder: (_) => const SignUpScreen(),
          settings: settings,
        );

      case home:
        return MaterialPageRoute(
          builder: (_) => const CarManagementScreen(),
          settings: settings,
        );

      case carView:
        final car = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => CarViewScreen(car: car),
          settings: settings,
        );

      case carEdit:
        final car = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => CarEditScreen(car: car),
          settings: settings,
        );

      case carAdd:
        return MaterialPageRoute(
          builder: (_) => const CarAddScreen(),
          settings: settings,
        );

      case requests:
        return MaterialPageRoute(
          builder: (_) => const RequestsScreen(),
          settings: settings,
        );

      case requestView:
        final request = settings.arguments as RentalRequest;
        return MaterialPageRoute(
          builder: (_) => RequestViewScreen(request: request),
          settings: settings,
        );

      case profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const SplashScreenWrapper(),
          settings: settings,
        );
    }
  }
}

/// Wrapper for SplashScreen that handles navigation after 2 seconds
class SplashScreenWrapper extends StatelessWidget {
  const SplashScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return SplashScreen(
      onFinished: () {
        // Navigate to welcome screen after splash
        Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
      },
      transitionDelay: const Duration(seconds: 2),
    );
  }
}

/// Wrapper for WelcomeScreen that handles navigation callbacks
class WelcomeScreenWrapper extends StatelessWidget {
  const WelcomeScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return WelcomeScreen(
      onSignUp: () {
        Navigator.of(context).pushNamed(AppRoutes.signup);
      },
      onLogin: () {
        Navigator.of(context).pushNamed(AppRoutes.login);
      },
    );
  }
}
