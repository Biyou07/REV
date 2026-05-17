import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/auth/user_repository.dart';
import '../../data/services/session_service.dart';
import '../../data/services/credentials_service.dart';
import '../../data/services/fcm_notification_service.dart';
import 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final UserRepository _userRepository;
  final CredentialsService _credentialsService = CredentialsService();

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

  void updateLastName(String value) {
    emit(state.copyWith({'lastName': value}));
  }

  void updatePhone(String value) {
    emit(state.copyWith({'phone': value}));
  }

  void updateLicenseNumber(String value) {
    emit(state.copyWith({'licenseNumber': value, 'licenseError': null}));
  }

  void updatePassword(String value) {
    emit(state.copyWith({'password': value}));
  }

  void updateConfirmPassword(String value) {
    emit(state.copyWith({'confirmPassword': value}));
  }

  void updateRememberMe(bool value) {
    emit(state.copyWith({'rememberMe': value}));
  }

  /// ----------------------------
  /// Validators
  /// ----------------------------

  String? validateFirstName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'First name is required';
    if (v.length < 2) return 'Enter a valid first name';
    // Only letters allowed
    final nameRegex = RegExp(r'^[a-zA-Z]+$');
    if (!nameRegex.hasMatch(v)) return 'Only letters allowed';
    return null;
  }

  String? validateLastName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Last name is required';
    if (v.length < 2) return 'Enter a valid last name';
    // Only letters allowed
    final nameRegex = RegExp(r'^[a-zA-Z]+$');
    if (!nameRegex.hasMatch(v)) return 'Only letters allowed';
    return null;
  }

  String? validateEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^.+@.+\..+$');
    if (!emailRegex.hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  String? validatePhone(String? value) {
    // Phone is optional, so only validate if not empty
    final v = (value ?? '').trim();
    if (v.isEmpty) return null; // Optional field

    // Must be exactly 10 digits (Algerian standard)
    final phoneRegex = RegExp(r'^\d{10}$');
    if (!phoneRegex.hasMatch(v)) {
      return 'Must be exactly 10 digits';
    }
    return null;
  }

  String? validateLicenseNumber(String? value) {
    // License number is optional, so only validate if not empty
    final v = (value ?? '').trim();
    if (v.isNotEmpty && v.length < 5) {
      return 'Enter a valid license number';
    }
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
    print('🚀 SIGNUP SUBMIT CALLED');
    print(
        'Current state - Email: ${state.email}, FirstName: ${state.firstName}, LastName: ${state.lastName}');

    final form = formKey.currentState;
    if (form == null) {
      print('❌ ERROR: Form key is null');
      return;
    }

    print('📋 Validating form...');
    if (!form.validate()) {
      print('❌ Form validation failed');
      return;
    }
    print('✅ Form validation passed');

    print('🔄 Setting isSubmitting to true');
    emit(state.copyWith({'isSubmitting': true, 'errorMessage': ''}));

    try {
      print('📞 Calling repository signup...');
      print('Data being sent:');
      print('  - FirstName: ${state.firstName.trim()}');
      print('  - LastName: ${state.lastName.trim()}');
      print('  - Email: ${state.email.trim()}');
      print(
          '  - Phone: ${state.phone.trim().isEmpty ? "null" : state.phone.trim()}');
      print(
          '  - License: ${state.licenseNumber.trim().isEmpty ? "null" : state.licenseNumber.trim()}');

      // Call repository to signup with all user data
      // Repository handles API communication and returns user ID on success
      final userId = await _userRepository.signup(
        firstName: state.firstName.trim(),
        lastName: state.lastName.trim(),
        email: state.email.trim(),
        password: state.password.trim(),
        phone: state.phone.trim().isEmpty ? null : state.phone.trim(),
        licenseNumber: state.licenseNumber.trim().isEmpty
            ? null
            : state.licenseNumber.trim(),
      );

      print('✅ SUCCESS: User created with ID: $userId');

      // Save the session with UUID
      SessionService.setCurrentUserId(userId);
      SessionService.setCurrentUserEmail(state.email.trim());

      // Update FCM token after successful signup
      try {
        await FcmNotificationService().onUserLogin();
        print('✅ FCM: Token updated after signup');
      } catch (e) {
        print('⚠️ FCM: Failed to update token after signup: $e');
        // Don't fail signup if FCM token update fails
      }

      // Save credentials if remember me is checked
      if (state.rememberMe) {
        await _credentialsService.saveCredentials(
          email: state.email.trim(),
          password: state.password.trim(),
        );
      } else {
        await _credentialsService.clearCredentials();
      }

      emit(state.copyWith({
        'isSubmitting': false,
        'ok': true,
        'emailError': null,
        'licenseError': null,
      }));
    } catch (e, st) {
      print('❌ ERROR during sign up: $e');
      print('Stack trace: $st');

      // Handle specific error messages from repository
      String errorMessage = e.toString().replaceFirst('Exception: ', '');
      Map<String, dynamic> stateUpdates = {
        'isSubmitting': false,
        'errorMessage': errorMessage,
      };

      // If error is about email already existing, set emailError
      if (errorMessage.contains('Email already exists')) {
        stateUpdates['emailError'] = 'Email already exists';
      }
      if (errorMessage.contains('License number already exists')) {
        stateUpdates['licenseError'] = 'License number already exists';
      }

      emit(state.copyWith(stateUpdates));
    }
  }

  void resetSubmission() {
    emit(state.copyWith({
      'ok': false,
      'errorMessage': '',
      'emailError': null,
      'licenseError': null,
    }));
  }
}
