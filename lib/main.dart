import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'Bloc/rental_state/rental_cubit.dart';
import 'Bloc/profile_state/profile_cubit.dart';
import 'Bloc/prefrences_state/theme_cubit.dart';
import 'Bloc/prefrences_state/locale_cubit.dart';
import 'Bloc/prefrences_state/locale_state.dart';
import 'Bloc/prefrences_state/theme_state.dart';
import 'data/repos/user_repository.dart';
import 'generated/l10n/app_localizations.dart';
import 'routes/app_routes.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RentalCubit()),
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