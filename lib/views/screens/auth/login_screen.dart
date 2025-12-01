import 'package:flutter/material.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid email or password')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double horiz = (size.width * 0.08).clamp(16, 28);
    final double spacing = (size.height * 0.02).clamp(12, 20);
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: AppColors.pureWhite,
        title: const Text('Log in'),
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
                      prefixIcon:
                          Icon(Icons.email_outlined, color: Colors.white70),
                    ),
                  ),
                  SizedBox(height: spacing),
                  TextFormField(
                    controller: controller.passwordController,
                    style: const TextStyle(color: Colors.white),
                    obscureText: _obscure,
                    validator: controller.validatePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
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
                    label: _isSubmitting ? 'Signing in…' : 'Sign in',
                    onPressed: _isSubmitting ? null : _submit,
                    isPrimary: true,
                  ),
                  SizedBox(height: spacing),
                  CustomButton(
                    label: 'Create an account',
                    onPressed: () => Navigator.of(context).pushNamed('/signup'),
                    isPrimary: false,
                    backgroundColor:
                        Colors.white10, // subtle contrast on dark bg
                    foregroundColor: AppColors.pureWhite,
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
