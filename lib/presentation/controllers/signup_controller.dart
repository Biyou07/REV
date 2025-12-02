import 'package:flutter/material.dart';

class SignUpController {
  SignUpController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  String? validateName(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Name is required';
    if (v.length < 2) return 'Enter a valid name';
    return null;
  }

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

  String? validateConfirmPassword(String? value) {
    final String v = (value ?? '').trim();
    if (v != passwordController.text.trim()) return 'Passwords do not match';
    return null;
  }

  bool submit() {
    final form = formKey.currentState;
    if (form == null) return false;
    if (!form.validate()) return false;
    return true; // Accept any valid input for MVP
  }

  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
  }
}
