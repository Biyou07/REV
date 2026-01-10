 import 'package:flutter/material.dart';
import '../../../controllers/signUp_controller.dart';
import '../../../core/constants.dart';
import '../../../core/ui_styles.dart';
import '../../../shared_widgets/custom_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_logo.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  late final SignupController _controller;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _controller = SignupController();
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
      Navigator.of(context).pushReplacementNamed('/home');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.signupSuccess)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double spacing = (size.height * 0.02).clamp(12, 20);

    return AuthScaffold(
      title: AppLocalizations.of(context)!.signUp,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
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
                    helperText: AppLocalizations.of(context)!.emailHelper,
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      color: AppColors.textPrimary,
                    ),
                    errorText: _controller.emailError,
                  ),
                ),
                SizedBox(height: spacing),
                TextFormField(
                  style: const TextStyle(color: AppColors.textPrimary),
                  validator: _controller.validateAgencyName,
                  textInputAction: TextInputAction.next,
                  onChanged: _controller.updateAgencyName,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.agencyName,
                    hintText: AppLocalizations.of(context)!.agencyNameHint,
                    helperText: AppLocalizations.of(context)!.agencyNameHelper,
                    prefixIcon: Icon(
                      Icons.business_outlined,
                      color: AppColors.textPrimary.withOpacity(0.7),
                    ),
                  ),
                ),
                SizedBox(height: spacing),
                TextFormField(
                  style: const TextStyle(color: AppColors.textPrimary),
                  obscureText: _obscurePassword,
                  validator: _controller.validatePassword,
                  textInputAction: TextInputAction.next,
                  onChanged: (value) {
                    _controller.updatePassword(value);
                  },
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.password,
                    prefixIcon: Icon(
                      Icons.lock_outline,
                      color: AppColors.textPrimary.withOpacity(0.7),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: spacing),
                TextFormField(
                  style: const TextStyle(color: AppColors.textPrimary),
                  obscureText: _obscureConfirm,
                  validator: _controller.validateConfirmPassword,
                  textInputAction: TextInputAction.done,
                  onChanged: _controller.updateConfirmPassword,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.confirmPassword,
                    prefixIcon: Icon(
                      Icons.lock_outline,
                      color: AppColors.textPrimary.withOpacity(0.7),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () => setState(
                        () => _obscureConfirm = !_obscureConfirm,
                      ),
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: spacing * 1.5),
                const AuthLogo(),
                SizedBox(height: spacing * 1.5),
                CustomButton(
                  label: _controller.isSubmitting
                      ? AppLocalizations.of(context)!.creatingAccount
                      : AppLocalizations.of(context)!.createAccount,
                  onPressed: _controller.isSubmitting ? null : _submit,
                  isPrimary: true,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
