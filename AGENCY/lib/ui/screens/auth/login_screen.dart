import 'package:flutter/material.dart';
import '../../../controllers/login_controller.dart';
import '../../../core/constants.dart';
import '../../../core/ui_styles.dart';
import '../../../shared_widgets/custom_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_logo.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginController _controller;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _controller = LoginController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_controller.isSubmitting) return;

    final success = await _controller.submit();
    if (success && mounted) {
      // TODO: Navigate to home screen when implemented
      Navigator.of(context).pushReplacementNamed('/home');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context)!.loginSuccess)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double spacing = (size.height * 0.02).clamp(12, 20);

    return AuthScaffold(
      title: AppLocalizations.of(context)!.logIn,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final hasError = _controller.passwordError != null;

          return Form(
            key: _controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: spacing * 2),
                TextFormField(
                  style: const TextStyle(color: AppColors.textPrimary),
                  keyboardType: TextInputType.emailAddress,
                  validator: _controller.validateEmail,
                  textInputAction: TextInputAction.next,
                  onChanged: _controller.updateEmail,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.email,
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      color: AppColors.textPrimary,
                    ),
                    enabledBorder: hasError
                        ? OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColors.error,
                              width: 1.6,
                            ),
                          )
                        : null,
                  ),
                ),
                SizedBox(height: spacing),
                TextFormField(
                  style: const TextStyle(color: AppColors.textPrimary),
                  obscureText: _obscure,
                  validator: _controller.validatePassword,
                  textInputAction: TextInputAction.done,
                  onChanged: _controller.updatePassword,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.password,
                    prefixIcon: Icon(
                      Icons.lock_outline,
                      color: AppColors.textPrimary.withOpacity(0.7),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    errorText: _controller.passwordError,
                    enabledBorder: hasError
                        ? OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColors.error,
                              width: 1.6,
                            ),
                          )
                        : null,
                  ),
                ),
                SizedBox(height: spacing * 1.5),
                const AuthLogo(),
                SizedBox(height: spacing * 1.5),
                CustomButton(
                  label: _controller.isSubmitting
                      ? AppLocalizations.of(context)!.signingIn
                      : AppLocalizations.of(context)!.logIn,
                  onPressed: _controller.isSubmitting ? null : _submit,
                  isPrimary: true,
                ),
                SizedBox(height: spacing),
                CustomButton(
                  label: AppLocalizations.of(context)!.createAccount,
                  onPressed: () => Navigator.of(context).pushNamed('/signup'),
                  isPrimary: false,
                  backgroundColor: AppColors.surfaceVariant,
                  foregroundColor: AppColors.textPrimary,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
