import 'dart:async';
import 'package:flutter/material.dart';
<<<<<<<< HEAD:lib/presentation/screens/welcome/splash_screen.dart

========
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/welcome/splash_screen.dart
import '../../../../core/constants/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen(
      {super.key,
      this.onFinished,
      this.transitionDelay = const Duration(seconds: 2)});

  final VoidCallback? onFinished;
  final Duration transitionDelay;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _transitionTimer;

  @override
  void initState() {
    super.initState();
    _transitionTimer = Timer(widget.transitionDelay, () {
      if (!mounted) return;
      widget.onFinished?.call();
    });
  }

  @override
  void dispose() {
    _transitionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.splash,
        ),
        width: double.infinity,
        height: double.infinity,
        child: Align(
          alignment: Alignment(0, -0.5), // X=0(center), Y=-0.5(upper half)
          child: Image.asset(
            'lib/assets/images/volvo_logo.png',
            width: screenWidth * 0.3,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
