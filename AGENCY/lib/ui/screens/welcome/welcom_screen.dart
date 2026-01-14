import 'package:flutter/material.dart';
import '../../../core/constants.dart';
import 'package:rev/generated/l10n/app_localizations.dart';

const double spacing = 16.0; // Define spacing as a constant
const double buttonHeight = 48.0; // Define button height as a constant

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.onSignUp, this.onLogin});

  final VoidCallback? onSignUp;
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/welcome_pic.png'),
            fit: BoxFit.cover,
          ),
        ),
        foregroundDecoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Color(0x26000000), Color(0x8C000000)],
            stops: [0.5, 0.75, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 60),
                Center(
                  child: Image.asset(
                    'assets/images/rev_logo.png',
                    width: 160,
                    fit: BoxFit.contain,
                  ),
                ),
                const Spacer(),

                // Bottom content: title + buttons
                Column(
                  children: [
                    Text(
                      AppLocalizations.of(context)!.manageFleet,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        color: AppColors.pureWhite,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: spacing * 1.5),
                    SizedBox(
                      height: buttonHeight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary,
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        onPressed: onSignUp,
                        child: Text(AppLocalizations.of(context)!.signUp),
                      ),
                    ),
                    const SizedBox(height: spacing),
                    SizedBox(
                      height: buttonHeight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.surface.withOpacity(0.85),
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onSurface,
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        onPressed: onLogin,
                        child: Text(AppLocalizations.of(context)!.logIn),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
