import 'package:flutter/material.dart';

class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Center(
      child: Image.asset(
        'assets/images/volvo_logo.png',
        width: (size.width * 0.28).clamp(90, 120),
        fit: BoxFit.contain,
      ),
    );
  }
}
