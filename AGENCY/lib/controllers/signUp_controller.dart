import 'package:flutter/material.dart';

class SignupController extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String _email = '';
  String _agencyName = '';
  String _password = '';
  String _confirmPassword = '';
  bool _isSubmitting = false;
  String? _emailError;

  // Getters
  String get email => _email;
  String get agencyName => _agencyName;
  String get password => _password;
  String get confirmPassword => _confirmPassword;
  bool get isSubmitting => _isSubmitting;
  String? get emailError => _emailError;

  /// Update email
  void updateEmail(String value) {
    _email = value;
    _emailError = null;
    notifyListeners();
  }

  /// Update agency name
  void updateAgencyName(String value) {
    _agencyName = value;
    notifyListeners();
  }

  /// Update password
  void updatePassword(String value) {
    _password = value;
    notifyListeners();
  }

  /// Update confirm password
  void updateConfirmPassword(String value) {
    _confirmPassword = value;
    notifyListeners();
  }

  /// Validators
  String? validateEmail(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^.+@.+\..+$');
    if (!emailRegex.hasMatch(v)) return 'Enter a valid email';
    if (_emailError != null) return _emailError;
    return null;
  }

  String? validateAgencyName(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Agency name is required';
    if (v.length < 2) return 'Enter a valid agency name';
    return null;
  }

  String? validatePassword(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Minimum 6 characters';
    return null;
  }

  String? validateConfirmPassword(String? value) {
    final String v = (value ?? '').trim();
    if (v != _password.trim()) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Submit signup
  Future<bool> submit() async {
    final form = formKey.currentState;
    if (form == null) return false;

    if (!form.validate()) return false;

    _isSubmitting = true;
    _emailError = null;
    notifyListeners();

    try {
      // TODO: Replace with actual registration logic
      // Check if email exists
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Mock email check - replace with real logic
      if (_email.trim() == 'test@agency.com') {
        _emailError = 'Email already exists';
        _isSubmitting = false;
        notifyListeners();

        WidgetsBinding.instance.addPostFrameCallback((_) {
          formKey.currentState?.validate();
        });
        return false;
      }

      // Mock success - replace with real logic
      // Create user and save session
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  /// Reset controller
  void reset() {
    _email = '';
    _agencyName = '';
    _password = '';
    _confirmPassword = '';
    _isSubmitting = false;
    _emailError = null;
    notifyListeners();
  }

  @override
  void dispose() {
    formKey.currentState?.dispose();
    super.dispose();
  }
}
