import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../ui/screens/welcome/welcom_screen.dart';
import '../ui/screens/welcome/splash_screen.dart';
import '../ui/screens/auth/signup_screen.dart';
import '../ui/screens/auth/login_screen.dart';
import '../ui/screens/cars_managment/car_managment_screen.dart'; // Keep this import if needed or for reference
import '../ui/screens/dashboard/dashboard_screen.dart';
import '../ui/screens/cars_managment/car_view_screen.dart';
import '../ui/screens/cars_managment/car_edit_screen.dart';
import '../ui/screens/cars_managment/car_add_screen.dart';
import '../ui/screens/requests/rental_requests.dart';
import '../ui/screens/requests/request_view_screen.dart';
import '../ui/screens/profile/profile_screen.dart';
import '../data/services/session_service.dart';
import '../data/services/credentials_service.dart';
import '../data/repos/auth/user_repository_impl.dart';
import '../BLOC/auth/login_cubit.dart';

/// Centralized route configuration class for agency app
class AppRoutes {
  // Route names
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String dashboard = '/dashboard';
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

      case dashboard:
        return MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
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
        final requestId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => RequestViewScreen(requestId: requestId),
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
      onFinished: () async {
        // Check if user is already logged in
        if (SessionService.isLoggedIn()) {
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
