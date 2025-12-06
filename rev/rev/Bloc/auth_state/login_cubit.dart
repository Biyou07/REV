import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/user_repository.dart';
import '../../data/services/session_service.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final UserRepository _userRepository;

  LoginCubit(this._userRepository) : super(LoginState.initial());

  /// ----------------------------
  /// Update Fields
  /// ----------------------------
  void updateEmail(String value) {
    emit(state.copyWith({'email': value, 'passwordError': null}));
  }

  void updatePassword(String value) {
    emit(state.copyWith({'password': value, 'passwordError': null}));
  }

  /// ----------------------------
  /// Validators
  /// ----------------------------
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
    if (state.passwordError != null) return state.passwordError;
    return null;
  }

  /// ----------------------------
  /// Submit (Login)
  /// ----------------------------
  Future<void> submit() async {
    final form = formKey.currentState;
    if (form == null) return;
    
    // Only check with database if fields aren't empty
    final email = state.email.trim();
    final password = state.password.trim();
    
    if (email.isEmpty || password.isEmpty) {
      // Just validate the form for empty fields
      form.validate();
      return;
    }

    // Validate form first
    if (!form.validate()) return;

    emit(state.copyWith({
      'isSubmitting': true,
      'errorMessage': '',
      'passwordError': null,
    }));

    try {
      final user = await _userRepository.login(
        email: email,
        password: password,
      );

      if (user == null) {
        emit(state.copyWith({
          'isSubmitting': false,
          'ok': false,
          'errorMessage': 'Invalid email or password',
          'passwordError': 'Invalid email or password',
        }));
        // Trigger form validation to show the error
        WidgetsBinding.instance.addPostFrameCallback((_) {
          formKey.currentState?.validate();
        });
        return;
      }

      // Save user ID to session
      if (user.id != null) {
        SessionService.setCurrentUserId(user.id!);
        SessionService.setCurrentUserEmail(user.email);
      }

      emit(state.copyWith({
        'isSubmitting': false,
        'ok': true,
        'user': user,
        'passwordError': null,
      }));
    } catch (e) {
      emit(state.copyWith({
        'isSubmitting': false,
        'ok': false,
        'errorMessage': e.toString(),
        'passwordError': 'Invalid email or password',
      }));
      // Trigger form validation to show the error
      WidgetsBinding.instance.addPostFrameCallback((_) {
        formKey.currentState?.validate();
      });
    }
  }

  void resetSubmission() {
    emit(state.copyWith({
      'ok': false,
      'errorMessage': '',
      'passwordError': null,
    }));
  }
}