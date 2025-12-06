import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  static const String _dummyEmail = 'test@example.com';
  static const String _dummyPassword = '123456';

  LoginCubit() : super(LoginState.initial());

  void updateEmail(String value) {
    emit(state.copyWith({'email': value}));
  }

  void updatePassword(String value) {
    emit(state.copyWith({'password': value}));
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

  Future<bool> submit() async {
    final form = formKey.currentState;
    if (form == null) return false;
    if (!form.validate()) return false;

    emit(state.copyWith({'isSubmitting': true}));

    // Simulate API call
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final email = state.email.trim();
    final password = state.password.trim();
    final isValid = email == _dummyEmail && password == _dummyPassword;

    emit(state.copyWith({
      'isSubmitting': false,
      'ok': isValid,
    }));

    return isValid;
  }

  void resetSubmission() {
    emit(state.copyWith({'ok': false}));
  }
}
