import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/rental_provider.dart';
import 'views/screens/rentals/my_rentals_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RentalProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'REV - Car Rentals',
        theme: ThemeData(
          primaryColor: const Color(0xFF7A3BE6),
          scaffoldBackgroundColor: const Color(0xFF0B0B0D),
          useMaterial3: true,
          textTheme: GoogleFonts.montserratTextTheme(),
        ),
        home: const MyRentalsScreen(),
      ),
    );
  }
}
