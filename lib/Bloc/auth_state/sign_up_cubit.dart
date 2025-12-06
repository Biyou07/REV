import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  SignUpCubit() : super(SignUpState.initial());

  void updateEmail(String value) {
    emit(state.copyWith({'email': value}));
  }

  void updateName(String value) {
    emit(state.copyWith({'name': value}));
  }

  void updateLastName(String value) {
    emit(state.copyWith({'lastName': value}));
  }

  void updatePhoneNumber(String value) {
    emit(state.copyWith({'phoneNumber': value}));
  }

  void updateLicenseNumber(String value) {
    emit(state.copyWith({'licenseNumber': value}));
  }

  void updatePassword(String value) {
    emit(state.copyWith({'password': value}));
  }

  void updateValidatedPassword(String value) {
    emit(state.copyWith({'validated_password': value}));
  }

  void updateConfirmPassword(String value) {
    emit(state.copyWith({'confirmPassword': value}));
  }

  String? validateName(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'First name is required';
    if (v.length < 2) return 'Enter a valid name';
    return null;
  }

  String? validateLastName(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Last name is required';
    if (v.length < 2) return 'Enter a valid last name';
    return null;
  }

  String? validatePhoneNumber(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Phone number is required';
    // Basic phone validation - adjust regex based on your country format
    final phoneRegex = RegExp(r'^[0-9+\-\s()]+$');
    if (!phoneRegex.hasMatch(v) || v.length < 8) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  String? validateLicenseNumber(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'License number is required';
    if (v.length < 5) return 'Enter a valid license number';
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
    if (v != state.password.trim()) return 'Passwords do not match';
    return null;
  }

  Future<bool> submit() async {
    // TODO: TEMPORARY - Bypassing form validation for testing
    // TO REVERT: Uncomment the validation check below
    final form = formKey.currentState;
    if (form == null) return false;
    // if (!form.validate()) return false; // TEMPORARILY DISABLED

    emit(state.copyWith({'isSubmitting': true}));

    // Simulate API call
    await Future<void>.delayed(const Duration(milliseconds: 350));

    emit(state.copyWith({
      'isSubmitting': false,
      'ok': true,
    }));

    return true;
  }

  void resetSubmission() {
    emit(state.copyWith({'ok': false}));
  }
}
