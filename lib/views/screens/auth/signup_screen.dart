import 'package:flutter/material.dart';
// removed custom text field for this page-specific dark style
import '../../widgets/custom_button.dart';
import '../../../../commons/constants.dart';
import '../../../../controllers/signup_controller.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  late final SignUpController controller;
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    controller = SignUpController();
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double horiz = (size.width * 0.08).clamp(16, 28);
    final double spacing = (size.height * 0.02).clamp(12, 20);
    // Intentionally removed title text per design; no need for computed title size.

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: AppColors.pureWhite,
        title: const Text('Sign Up'),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.white.withOpacity(0.12)),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: horiz, vertical: spacing),
          child: Theme(
            data: Theme.of(context).copyWith(
              inputDecorationTheme: InputDecorationTheme(
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.85)),
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                helperStyle: TextStyle(
                    color: Colors.white.withOpacity(0.5), fontSize: 11),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.18)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.6),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: spacing * 2),
                  TextFormField(
                    controller: controller.emailController,
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.emailAddress,
                    validator: controller.validateEmail,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      helperText:
                          "Enter your first name as it appears in your driver's licence",
                      prefixIcon:
                          Icon(Icons.email_outlined, color: Colors.white70),
                    ),
                  ),
                  SizedBox(height: spacing),
                  TextFormField(
                    controller: controller.nameController,
                    style: const TextStyle(color: Colors.white),
                    validator: controller.validateName,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'First name',
                      helperText:
                          "Enter your last name as it appears in your driver's licence",
                      prefixIcon:
                          Icon(Icons.person_outline, color: Colors.white70),
                    ),
                  ),
                  SizedBox(height: spacing),
                  TextFormField(
                    controller: controller.passwordController,
                    style: const TextStyle(color: Colors.white),
                    obscureText: _obscure,
                    validator: controller.validatePassword,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon:
                          const Icon(Icons.lock_outline, color: Colors.white70),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        icon: Icon(
                            _obscure ? Icons.visibility_off : Icons.visibility),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  SizedBox(height: spacing),
                  TextFormField(
                    controller: controller.confirmPasswordController,
                    style: const TextStyle(color: Colors.white),
                    obscureText: _obscureConfirm,
                    validator: controller.validateConfirmPassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: 'Confirm password',
                      prefixIcon:
                          const Icon(Icons.lock_outline, color: Colors.white70),
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                        icon: Icon(_obscureConfirm
                            ? Icons.visibility_off
                            : Icons.visibility),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  SizedBox(height: spacing * 1.5),
                  // Brand logo below fields per design
                  Center(
                    child: Image.asset(
                      'lib/assets/images/volvo_logo.png',
                      width: (size.width * 0.28).clamp(90, 120),
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(height: spacing * 1.5),
                  CustomButton(
                    label: _isSubmitting ? 'Creating…' : 'Create account',
                    onPressed: _isSubmitting ? null : _submit,
                    isPrimary: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
