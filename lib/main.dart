import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';
import 'Bloc/rental_state/rental_cubit.dart';
import 'Bloc/favorites_state/favorites_cubit.dart';
import 'Bloc/rentals_state/rentals_cubit.dart';
import 'Bloc/profile_state/profile_cubit.dart';
import 'Bloc/prefrences_state/theme_cubit.dart';
import 'Bloc/prefrences_state/locale_cubit.dart';
import 'Bloc/prefrences_state/locale_state.dart';
import 'Bloc/prefrences_state/theme_state.dart';
import 'data/repos/user_repository.dart';
import 'data/repos/favorites_repository.dart';
import 'data/repos/rentals_repository.dart';
import 'data/services/session_service.dart';
import 'generated/l10n/app_localizations.dart';
import 'routes/app_routes.dart';

void main() {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RentalCubit()), // Legacy - now persists to DB
        BlocProvider(
          create: (_) {
            final userId = SessionService.getCurrentUserId();
            return FavoritesCubit(
              favoritesRepository: FavoritesRepository(),
              userId: userId!,
            )..loadFavorites();
          },
        ),
        BlocProvider(
          create: (_) {
            final userId = SessionService.getCurrentUserId();
            return RentalsCubit(
              rentalsRepository: RentalsRepository(),
              userId: userId!,
            )..loadRentals();
          },
        ),
        BlocProvider(create: (_) => ProfileCubit(UserRepository())),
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