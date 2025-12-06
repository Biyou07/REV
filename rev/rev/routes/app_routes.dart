import 'package:flutter/material.dart';
import '../ui/screens/welcome/splash_screen.dart';
import '../ui/screens/welcome/welcome_screen.dart';
import '../ui/screens/auth/login_screen.dart';
import '../ui/screens/auth/signup_screen.dart';
import '../ui/screens/homescreen/home_screen.dart';
import '../ui/screens/rentals/screens/car_details_screen.dart';
import '../ui/screens/rentals/screens/my_favourites.dart';
import '../ui/screens/rentals/screens/my_rentals_screen.dart';
import '../ui/screens/profile/profile_screen.dart';
import '../ui/screens/search/search_screen.dart';

/// Centralized route configuration class for scalable routing
class AppRoutes {
  // Route names
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String carDetails = '/car-details';
  static const String myFavorites = '/my-favorites';
  static const String myRentals = '/my-rentals';
  static const String search = '/search';
  static const String userProfile = '/profile';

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
          builder: (_) => const HomeScreen(),
          settings: settings,
        );

      case userProfile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );

      case carDetails:
        final args = settings.arguments;
        if (args is int) {
          return MaterialPageRoute(
            builder: (_) => CarDetailsScreen(
              carId: args,
              heroTag: 'car',
            ),
            settings: settings,
          );
        }
        throw ArgumentError('Car ID (int) argument required for car details');

      case myFavorites:
        return MaterialPageRoute(
          builder: (_) => const MyFavouritesScreen(),
          settings: settings,
        );

      case myRentals:
        return MaterialPageRoute(
          builder: (_) => const MyRentalsScreen(),
          settings: settings,
        );

      case search:
        return MaterialPageRoute(
          builder: (_) => const SearchScreen(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const SplashScreenWrapper(),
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