import 'package:flutter/material.dart';
import '../../../controllers/login_controller.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/custom_button.dart';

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
      // Navigator.of(context).pushReplacementNamed('/home');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Login successful!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double horiz = (size.width * 0.08).clamp(16, 28);
    final double spacing = (size.height * 0.02).clamp(12, 20);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        title: const Text(
          'Log In',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.textPrimary.withValues(alpha: 0.12),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: horiz, vertical: spacing),
          child: Theme(
            data: Theme.of(context).copyWith(
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: AppColors.surfaceVariant.withValues(alpha: 0.5),
                labelStyle: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                hintStyle: TextStyle(
                  color: AppColors.textPrimary.withOpacity(0.7),
                  fontSize: 14,
                ),
                helperStyle: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: AppColors.textPrimary.withValues(alpha: 0.2),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: AppColors.textPrimary.withValues(alpha: 0.2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.error,
                    width: 1.6,
                  ),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.error,
                    width: 1.6,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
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
                          labelText: 'Email',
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
                          labelText: 'Password',
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: AppColors.textPrimary.withOpacity(0.7),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility,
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
                      Center(
                        child: Image.asset(
                          'lib/assets/images/volvo_logo.png',
                          width: (size.width * 0.28).clamp(90, 120),
                          fit: BoxFit.contain,
                        ),
                      ),
                      SizedBox(height: spacing * 1.5),
                      CustomButton(
                        label: _controller.isSubmitting
                            ? 'Signing In...'
                            : 'Sign In',
                        onPressed: _controller.isSubmitting ? null : _submit,
                        isPrimary: true,
                      ),
                      SizedBox(height: spacing),
                      CustomButton(
                        label: 'Create Account',
                        onPressed: () =>
                            Navigator.of(context).pushNamed('/signup'),
                        isPrimary: false,
                        backgroundColor: AppColors.surfaceVariant,
                        foregroundColor: AppColors.textPrimary,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
