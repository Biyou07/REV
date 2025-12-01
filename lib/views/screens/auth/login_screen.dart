import 'package:flutter/material.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../../../commons/constants.dart';
import '../../../../controllers/login_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginController controller;
  bool _obscure = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    controller = LoginController();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    final bool ok = controller.submit();
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (ok) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.invalidEmailOrPassword)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final double horiz = (size.width * 0.08).clamp(16, 28);
    final double spacing = (size.height * 0.02).clamp(12, 20);
    final double titleSize = (size.width * 0.08).clamp(22, 34);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: horiz, vertical: spacing),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.logIn,
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: spacing * 2),
                CustomTextField(
                  controller: controller.emailController,
                  label: l10n.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: controller.validateEmail,
                  textInputAction: TextInputAction.next,
                  prefixIcon: Icons.email_outlined,
                ),
                SizedBox(height: spacing),
                TextFormField(
                  controller: controller.passwordController,
                  obscureText: _obscure,
                  validator: controller.validatePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: l10n.password,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                SizedBox(height: spacing * 1.5),
                CustomButton(
                  label: _isSubmitting ? l10n.signingIn : l10n.signIn,
                  onPressed: _isSubmitting ? null : _submit,
                  isPrimary: true,
                ),
                SizedBox(height: spacing),
                CustomButton(
                  label: l10n.createAnAccount,
                  onPressed: () => Navigator.of(context).pushNamed('/signup'),
                  isPrimary: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


