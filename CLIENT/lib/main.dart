import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'Bloc/favorites_state/favorites_cubit.dart';
import 'Bloc/rentals_state/rentals_cubit.dart';
import 'Bloc/profile_state/profile_cubit.dart';
import 'Bloc/prefrences_state/theme_cubit.dart';
import 'Bloc/prefrences_state/locale_cubit.dart';
import 'Bloc/prefrences_state/locale_state.dart';
import 'Bloc/prefrences_state/theme_state.dart';
import 'data/repos/auth/user_repository_impl.dart';
import 'data/repos/api/favorites_repository_api.dart';
import 'data/repos/api/rentals_repository_api.dart';
import 'data/services/session_service.dart';
import 'generated/l10n/app_localizations.dart';
import 'routes/app_routes.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Backend base URL - use localhost on macOS, or 172.20.10.2 for physical iOS device
    const baseUrl = 'http://localhost:3000';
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
              favoritesRepository: FavoritesRepositoryApi(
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
              rentalsRepository: RentalsRepositoryApi(
                baseUrl: baseUrl,
                sessionService: sessionService,
              ),
              userId: userId,
            )..loadRentals();
          },
        ),
        BlocProvider(create: (_) => ProfileCubit(UserRepositoryImpl())),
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
