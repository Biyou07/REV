import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/user_repository.dart';
import '../../data/services/session_service.dart';
import 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final UserRepository _userRepository;

  SignUpCubit(this._userRepository) : super(SignUpState.initial());

  /// ----------------------------
  /// Update Fields
  /// ----------------------------

  void updateEmail(String value) {
    emit(state.copyWith({'email': value, 'emailError': null}));
  }

  void updateFirstName(String value) {
    emit(state.copyWith({'firstName': value}));
  }

  void updatePassword(String value) {
    emit(state.copyWith({'password': value}));
  }

  void updateConfirmPassword(String value) {
    emit(state.copyWith({'confirmPassword': value}));
  }

  /// ----------------------------
  /// Validators
  /// ----------------------------

  String? validateFirstName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'First name is required';
    if (v.length < 2) return 'Enter a valid first name';
    return null;
  }

  String? validateEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^.+@.+\..+$');
    if (!emailRegex.hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  String? validatePassword(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Minimum 6 characters';
    return null;
  }

  String? validateConfirmPassword(String? value) {
    final v = (value ?? '').trim();
    if (v != state.password.trim()) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// ----------------------------
/// Submit (Sign Up)
/// ----------------------------
  Future<void> submit() async {
    final form = formKey.currentState;
    if (form == null) {
      print('Form key is null');
      return;
    }

    if (!form.validate()) {
      print('Form validation failed');
      return;
    }

    emit(state.copyWith({'isSubmitting': true, 'errorMessage': ''}));

    try {
      // Check if email already exists
      final emailExists = await _userRepository.emailExists(state.email.trim());
      if (emailExists) {
        print('Email already exists: ${state.email.trim()}');
        emit(state.copyWith({
          'isSubmitting': false,
          'errorMessage': 'Email already exists',
          'emailError': 'Email already exists',
        }));
        return;
      }

      // Create user in the database
      final id = await _userRepository.createUser(
        firstName: state.firstName.trim(),
        email: state.email.trim(),
        password: state.password.trim(),
      );

      print('User created with ID: $id');

      SessionService.setCurrentUserId(id);
      SessionService.setCurrentUserEmail(state.email.trim());

      emit(state.copyWith({
        'isSubmitting': false,
        'ok': true,
        'emailError': null,
      }));
    } catch (e, st) {
      print('Error during sign up: $e\n$st');
      emit(state.copyWith({
        'isSubmitting': false,
        'errorMessage': e.toString(),
      }));
    }
  }

  void resetSubmission() {
    emit(state.copyWith({'ok': false, 'errorMessage': '', 'emailError': null}));
  }
}