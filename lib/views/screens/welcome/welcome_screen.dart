import 'package:flutter/material.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../../commons/constants.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.onSignUp, this.onLogin});

  final VoidCallback? onSignUp;
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    double clamp(double v, double min, double max) => v.clamp(min, max);
    final double horiz = clamp(size.width * 0.06, 16, 28);
    final double logoWidth = clamp(size.width * 0.32, 96, 160);
    final double titleSize = clamp(size.width * 0.09, 24, 40);
    final double buttonHeight = clamp(size.height * 0.07, 48, 56);
    final double spacing = clamp(size.height * 0.02, 12, 20);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('welcome_pic.png'),
            fit: BoxFit.cover,
          ),
        ),
        // Use a foregroundDecoration for the bottom scrim instead of a Stack
        foregroundDecoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              AppColors.pureBlack.withOpacity(0.15),
              AppColors.pureBlack.withOpacity(0.55),
            ],
            stops: const [0.5, 0.75, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(horiz, 0, horiz, horiz),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: clamp(size.height * 0.08, 24, 80)),
                // Top logo (no Stack): position with spacers
                Center(
                  child: Image.asset(
                    'assets/images/volvo_logo.png',
                    width: logoWidth,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
