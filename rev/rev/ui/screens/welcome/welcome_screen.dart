import 'package:flutter/material.dart';
import '../../../../core/constants/constants.dart';
import '../../../../generated/l10n/app_localizations.dart';

const double spacing = 16.0;
const double buttonHeight = 48.0;

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.onSignUp, this.onLogin});

  final VoidCallback? onSignUp;
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) {
    // Initialize localization
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('lib/assets/images/welcome_pic.png'),
            fit: BoxFit.cover,
          ),
        ),
        foregroundDecoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Color(0x26000000),
              Color(0x8C000000),
            ],
            stops: [0.5, 0.75, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                // If there were a Title or Subtitle text widget here, 
                // you would use l10n.welcomeTitle etc.
                // Assuming currently there is no text based on the snippet provided.
                
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: buttonHeight,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.textOnPrimary,
                              shape: const StadiumBorder(),
                              elevation: 0,
                            ),
                            onPressed: onSignUp,
                            child: Text(l10n.signUpAction),
                          ),
                        ),
                        const SizedBox(height: spacing),
                        SizedBox(
                          height: buttonHeight,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.surface.withOpacity(0.85),
                              foregroundColor: AppColors.pureWhite,
                              shape: const StadiumBorder(),
                              elevation: 0,
                            ),
                            onPressed: onLogin,
                            child: Text(l10n.logInAction),
                          ),
                        ),
                      ],
                    );
                  },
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