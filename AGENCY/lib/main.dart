import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'routes/app_routes.dart';
import 'BLOC/request/rental_request_cubit.dart';
import 'BLOC/cars/cars_cubit.dart';
import 'data/repos/rentals_repository_impl.dart';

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
        BlocProvider(create: (context) => CarsCubit()),
      ],
      child: MaterialApp(
        title: 'Car Rental Agency',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}
