import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'routes/app_routes.dart';
import 'BLOC/request/rental_request_cubit.dart';
import 'BLOC/profile/profile_cubit.dart';
import 'repositories/agency_repository.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => RequestsCubit()..loadRequests()),
        BlocProvider(create: (context) => ProfileCubit(MockAgencyRepository())),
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
