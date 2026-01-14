import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import '../ui/screens/notifications/notifications_screen.dart';
import '../Bloc/prefrences_state/theme_cubit.dart';
import '../Bloc/prefrences_state/locale_cubit.dart';
import '../data/services/session_service.dart';
import '../data/services/credentials_service.dart';
import '../data/repos/auth/user_repository_impl.dart';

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
  static const String notifications = '/notifications';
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
        if (args is String) {
          return MaterialPageRoute(
            builder: (_) => CarDetailsScreen(
              carId: args,
              heroTag: 'car',
            ),
            settings: settings,
          );
        }
        // Fallback for backward compatibility - shouldn't happen with UUIDs
        return MaterialPageRoute(
          builder: (_) => CarDetailsScreen(
            carId: args.toString(),
            heroTag: 'car',
          ),
          settings: settings,
        );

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

      case notifications:
        return MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );

      case search:
        final String? initialAgency = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => SearchScreen(initialAgency: initialAgency),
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
      onFinished: () async {
        // Check if user is already logged in
        if (SessionService.isLoggedIn()) {
          // User is logged in, load their preferences
          await context.read<ThemeCubit>().loadThemePreference();
          await context.read<LocaleCubit>().loadLocalePreference();

          // Navigate to home
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
          return;
        }

        // Check for saved credentials and auto-login
        final credentialsService = CredentialsService();
        final credentials = await credentialsService.loadCredentials();
        
        if (credentials != null) {
          // Try to auto-login with saved credentials
          try {
            final userRepository = UserRepositoryImpl();
            final userId = await userRepository.login(
              email: credentials['email']!,
              password: credentials['password']!,
            );
            
            // Save session
            SessionService.setCurrentUserId(userId);
            SessionService.setCurrentUserEmail(credentials['email']!);
            
            // Load user preferences
            await context.read<ThemeCubit>().loadThemePreference();
            await context.read<LocaleCubit>().loadLocalePreference();
            
            // Navigate to home
            Navigator.of(context).pushReplacementNamed(AppRoutes.home);
            return;
          } catch (e) {
            // Auto-login failed, clear saved credentials
            await credentialsService.clearCredentials();
          }
        }

        // No saved credentials or auto-login failed, go to welcome screen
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
