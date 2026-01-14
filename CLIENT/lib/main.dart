import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'Bloc/favorites_state/favorites_cubit.dart';
import 'Bloc/rentals_state/rentals_cubit.dart';
import 'Bloc/profile_state/profile_cubit.dart';
import 'Bloc/notifications_state/notifications_cubit.dart';
import 'Bloc/prefrences_state/theme_cubit.dart';
import 'Bloc/prefrences_state/locale_cubit.dart';
import 'Bloc/prefrences_state/locale_state.dart';
import 'Bloc/prefrences_state/theme_state.dart';
import 'data/repos/auth/user_repository_impl.dart';
import 'data/repos/favorites/favorites_repository_impl.dart';
import 'data/repos/rentals/rentals_repository_impl.dart';
import 'data/repos/notifications/notifications_repository_impl.dart';
import 'data/services/session_service.dart';
import 'data/services/fcm_notification_service.dart';
import 'generated/l10n/app_localizations.dart';
import 'routes/app_routes.dart';
import 'core/constants/constants.dart';

// Background message handler - must be top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('🔔 FCM: Background message received');
  print('   Title: ${message.notification?.title}');
  print('   Body: ${message.notification?.body}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase only on iOS and Android (not macOS/Web)
  // macOS doesn't support FCM push notifications
  print('🔍 Platform check: ${Platform.operatingSystem}');
  print('   isIOS: ${Platform.isIOS}');
  print('   isAndroid: ${Platform.isAndroid}');
  
  if (Platform.isIOS || Platform.isAndroid) {
    try {
      print('🔥 Initializing Firebase...');
      await Firebase.initializeApp();
      print('✅ Firebase initialized successfully');
      
      // Set up background message handler (iOS/Android only)
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      print('✅ Background message handler registered');
      
      // Initialize FCM Notification Service (iOS/Android only)
      print('🔔 Starting FCM Notification Service initialization...');
      await FcmNotificationService().initialize();
      print('✅ FCM Notification Service initialization complete');
    } catch (e, stackTrace) {
      print('❌ Firebase initialization error: $e');
      print('   Stack trace: $stackTrace');
      // Continue app initialization even if Firebase fails
    }
  } else {
    print('ℹ️ Firebase/FCM skipped on ${Platform.operatingSystem} (not supported)');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Use centralized backend URL from constants
    final baseUrl = AppConstants.backendBaseUrl;
    final sessionService = SessionService();

    print('\n════════════════════════════════════════════════');
    print('🚀 APP INITIALIZATION');
    print('════════════════════════════════════════════════');
    print('🔐 Session Status:');
    print('   - Logged in: ${SessionService.isLoggedIn()}');
    print('   - User ID (UUID): ${SessionService.getCurrentUserId()}');
    print('   - User ID (int): ${SessionService.getCurrentUserIdAsInt()}');
    print('   - Email: ${SessionService.getCurrentUserEmail()}');
    print('   - Has Token: ${SessionService.getToken() != null}');
    print('🌐 Backend URL: $baseUrl');
    print('════════════════════════════════════════════════\n');

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final userId = SessionService.getCurrentUserIdAsInt() ?? 0;
            print('\n📦 Creating FavoritesCubit...');
            print('   - User ID: $userId');
            print('   - Base URL: $baseUrl');

            return FavoritesCubit(
              favoritesRepository: FavoritesRepositoryImpl(
                baseUrl: baseUrl,
                sessionService: sessionService,
              ),
              userId: userId,
            )..loadFavorites();
          },
        ),
        BlocProvider(
          create: (_) {
            final userId = SessionService.getCurrentUserIdAsInt() ?? 0;
            print('\n📦 Creating RentalsCubit...');
            print('   - User ID: $userId');
            print('   - Base URL: $baseUrl');

            return RentalsCubit(
              rentalsRepository: RentalsRepositoryImpl(
                baseUrl: baseUrl,
                sessionService: sessionService,
              ),
              userId: userId,
            )..loadRentals();
          },
        ),
        BlocProvider(create: (_) => ProfileCubit(UserRepositoryImpl())),
        BlocProvider(
          create: (_) {
            print('\n📦 Creating NotificationsCubit...');
            print('   - Base URL: $baseUrl');
            final cubit = NotificationsCubit(
              repository: NotificationsRepositoryImpl(
                baseUrl: baseUrl,
                sessionService: sessionService,
              ),
            );
            // Set cubit in FCM service for refreshing notifications
            FcmNotificationService().setNotificationsCubit(cubit);
            return cubit;
          },
        ),
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => LocaleCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return BlocBuilder<LocaleCubit, LocaleState>(
            builder: (context, localeState) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                title: 'REV - Car Rentals',
                theme: themeState.lightTheme,
                darkTheme: themeState.darkTheme,
                themeMode: themeState.materialThemeMode,
                locale: localeState.locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                initialRoute: AppRoutes.splash,
                onGenerateRoute: AppRoutes.generateRoute,
              );
            },
          );
        },
      ),
    );
  }
}
