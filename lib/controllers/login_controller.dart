import 'package:flutter/material.dart';

class LoginController {
  LoginController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  static const String _dummyEmail = 'test@example.com';
  static const String _dummyPassword = '123456';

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
    if (v.length < 6) return 'Minimum 6 characters';
    return null;
  }

  bool submit() {
    final form = formKey.currentState;
    if (form == null) return false;
    if (!form.validate()) return false;
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    return email == _dummyEmail && password == _dummyPassword;
  }

  void dispose() {
    emailController.dispose();
    passwordController.dispose();
  }
}


