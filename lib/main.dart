import 'package:flutter/material.dart';
import 'views/screens/welcome/splash_screen.dart';
import 'views/screens/welcome/welcome_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WelcomeScreen(
      ),
    );
  }
}
