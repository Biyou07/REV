import 'package:flutter/material.dart';
import '../../../../core/constants.dart';

class WelcomeBackground extends StatelessWidget {
  final Widget child;

  const WelcomeBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/welcome_pic.png'),
          fit: BoxFit.cover,
        ),
      ),
      foregroundDecoration: const BoxDecoration(
        gradient: AppGradients.welcomeOverlay,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: child,
        ),
      ),
    );
  }
}
