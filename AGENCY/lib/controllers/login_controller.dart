import 'package:flutter/material.dart';

class LoginController extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String _email = '';
  String _password = '';
  bool _isSubmitting = false;
  String? _passwordError;

  // Getters
  String get email => _email;
  String get password => _password;
  bool get isSubmitting => _isSubmitting;
  String? get passwordError => _passwordError;

  /// Update email
  void updateEmail(String value) {
    _email = value;
    _passwordError = null;
    notifyListeners();
  }

  /// Update password
  void updatePassword(String value) {
    _password = value;
    _passwordError = null;
    notifyListeners();
  }

  /// Validators
  String? validateEmail(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^.+@.+\..+$');
    if (!emailRegex.hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  String? validatePassword(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Password is required';
    if (_passwordError != null) return _passwordError;
    return null;
  }

  /// Submit login
  Future<bool> submit() async {
    final form = formKey.currentState;
    if (form == null) return false;

    final emailTrimmed = _email.trim();
    final passwordTrimmed = _password.trim();

    // Check for empty fields
    if (emailTrimmed.isEmpty || passwordTrimmed.isEmpty) {
      form.validate();
      return false;
    }

    // Validate form first
    if (!form.validate()) return false;

    _isSubmitting = true;
    _passwordError = null;
    notifyListeners();

    try {
      // TODO: Replace with actual authentication logic
      // final user = await _userRepository.login(
      //   email: emailTrimmed,
      //   password: passwordTrimmed,
      // );

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Mock validation - replace with real logic
      if (emailTrimmed == 'test@agency.com' && passwordTrimmed == 'password') {
        // Success - save session here when implemented
        // SessionService.setCurrentUserId(user.id);
        // SessionService.setCurrentUserEmail(user.email);

        _isSubmitting = false;
        notifyListeners();
        return true;
      } else {
        _passwordError = 'Invalid email or password';
        _isSubmitting = false;
        notifyListeners();

        WidgetsBinding.instance.addPostFrameCallback((_) {
          formKey.currentState?.validate();
        });
        return false;
      }
    } catch (e) {
      _passwordError = 'Invalid email or password';
      _isSubmitting = false;
      notifyListeners();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        formKey.currentState?.validate();
      });
      return false;
    }
  }

  /// Reset controller
  void reset() {
    _email = '';
    _password = '';
    _isSubmitting = false;
    _passwordError = null;
    notifyListeners();
  }

  @override
  void dispose() {
    formKey.currentState?.dispose();
    super.dispose();
  }
}
