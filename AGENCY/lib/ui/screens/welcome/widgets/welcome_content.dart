import 'package:flutter/material.dart';
import '../../../../core/constants.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class WelcomeContent extends StatelessWidget {
  final VoidCallback? onSignUp;
  final VoidCallback? onLogin;

  static const double spacing = 16.0;
  static const double buttonHeight = 48.0;

  const WelcomeContent({
    super.key,
    this.onSignUp,
    this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 60),
        Center(
          child: Image.asset(
            'assets/images/volvo_logo.png',
            width: 120,
            fit: BoxFit.contain,
          ),
        ),
        const Spacer(),

        // Bottom content: title + buttons
        Column(
          children: [
            Text(
              AppLocalizations.of(context)!.welcomeTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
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
                  foregroundColor: AppColors.textOnPrimary,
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
                  backgroundColor: AppColors.surface.withOpacity(0.85),
                  foregroundColor: AppColors.pureWhite,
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
    );
  }
}
