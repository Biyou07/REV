import 'package:flutter/material.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../../commons/constants.dart';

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
                const SizedBox(height: 60),
                Center(
                  child: Image.asset(
                    'assets/images/volvo_logo.png',
                    width: 120,
                    fit: BoxFit.contain,
                    color: AppColors.pureBlack,
                  ),
                ),
                const Spacer(),

                // Bottom content: title + buttons
                Builder(
                  builder: (context) {
                    final l10n = AppLocalizations.of(context)!;
                    return Column(
                      children: [
                        Text(
                          l10n.findYourDrive,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: titleSize,
                            color: AppColors.pureWhite,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: spacing * 1.5),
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
                            child: Text(l10n.signUp),
                          ),
                        ),
                        SizedBox(height: spacing),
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
                            child: Text(l10n.logIn),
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
