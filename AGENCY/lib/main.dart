import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'routes/app_routes.dart';
import 'BLOC/request/rental_request_cubit.dart';
import 'BLOC/cars/cars_cubit.dart';
import 'BLOC/profile/profile_cubit.dart';
import 'data/repos/rentals_repository_impl.dart';
import 'data/repos/cars_repository_impl.dart';
import 'repositories/agency_repository.dart';
import 'BLOC/preferences/theme_cubit.dart';
import 'BLOC/preferences/theme_state.dart';
import 'BLOC/preferences/locale_cubit.dart';
import 'BLOC/preferences/locale_state.dart';
import 'generated/l10n/app_localizations.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              RequestsCubit(RentalsRepositoryImpl())..loadRequests(),
        ),
        BlocProvider(
          create: (context) => CarsCubit(carsRepository: CarsRepositoryImpl()),
        ),
        BlocProvider(create: (context) => ProfileCubit(AgencyRepository())),
        BlocProvider(create: (context) => ThemeCubit()),
        BlocProvider(create: (context) => LocaleCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return BlocBuilder<LocaleCubit, LocaleState>(
            builder: (context, localeState) {
              return MaterialApp(
                title: 'Car Rental Agency',
                debugShowCheckedModeBanner: false,
                theme: themeState.lightTheme,
                darkTheme: themeState.darkTheme,
                themeMode: _getThemeMode(themeState.themeMode),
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

  ThemeMode _getThemeMode(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }
}
