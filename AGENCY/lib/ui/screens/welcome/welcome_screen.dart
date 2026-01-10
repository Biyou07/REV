import 'package:flutter/material.dart';
import 'widgets/welcome_background.dart';
import 'widgets/welcome_content.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.onSignUp, this.onLogin});

  final VoidCallback? onSignUp;
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WelcomeBackground(
        child: WelcomeContent(
          onSignUp: onSignUp,
          onLogin: onLogin,
        ),
      ),
    );
  }
}
