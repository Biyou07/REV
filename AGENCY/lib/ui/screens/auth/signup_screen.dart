import 'package:flutter/material.dart';
import '../../../controllers/signup_controller.dart';
import '../../../shared_widgets/custom_button.dart';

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
      // TODO: Navigate to home screen when implemented
      // Navigator.of(context).pushReplacementNamed('/home');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double horiz = (size.width * 0.08).clamp(16, 28);
    final double spacing = (size.height * 0.02).clamp(12, 20);

    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
        title: Text(
          'Sign Up',
          style: TextStyle(color: theme.colorScheme.onSurface),
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: horiz, vertical: spacing),
          child: Theme(
            data: Theme.of(context).copyWith(
              inputDecorationTheme: Theme.of(context).inputDecorationTheme
                  .copyWith(
                    labelStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.85),
                    ),
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                    helperStyle: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                      fontSize: 11,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: theme.colorScheme.onSurface.withOpacity(0.18),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: theme.colorScheme.primary,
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
                return Form(
                  key: _controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: spacing * 2),
                      TextFormField(
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        keyboardType: TextInputType.emailAddress,
                        validator: _controller.validateEmail,
                        textInputAction: TextInputAction.next,
                        onChanged: _controller.updateEmail,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          helperText: 'Use your business email address',
                          prefixIcon: const Icon(Icons.email_outlined),
                          errorText: _controller.emailError,
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        validator: _controller.validateAgencyName,
                        textInputAction: TextInputAction.next,
                        onChanged: _controller.updateAgencyName,
                        decoration: InputDecoration(
                          labelText: 'Agency Name',
                          hintText: 'e.g. Atlas Rent Cars',
                          helperText: 'This name will be visible to customers.',
                          prefixIcon: Icon(
                            Icons.business_outlined,
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        obscureText: _obscurePassword,
                        validator: _controller.validatePassword,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          _controller.updatePassword(value);
                        },
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        obscureText: _obscureConfirm,
                        validator: _controller.validateConfirmPassword,
                        textInputAction: TextInputAction.done,
                        onChanged: _controller.updateConfirmPassword,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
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
                        label: _controller.isSubmitting
                            ? 'Creating…'
                            : 'Create account',
                        onPressed: _controller.isSubmitting ? null : _submit,
                        isPrimary: true,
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
