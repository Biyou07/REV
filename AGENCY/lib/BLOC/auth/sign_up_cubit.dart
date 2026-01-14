import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/auth/user_repository.dart';
import '../../data/services/session_service.dart';
import '../../data/services/credentials_service.dart';
import 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  final GlobalKey<FormState> formKey;
  final UserRepository _userRepository;
  final CredentialsService _credentialsService = CredentialsService();

  SignUpCubit(this._userRepository, {GlobalKey<FormState>? formKey})
    : formKey = formKey ?? GlobalKey<FormState>(),
      super(SignUpState.initial());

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

  void updateAgencyName(String value) {
    emit(state.copyWith({'agencyName': value}));
  }

  void updatePhone(String value) {
    emit(state.copyWith({'phone': value}));
  }

  void updateAddress(String value) {
    emit(state.copyWith({'address': value}));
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

  String? validateAgencyName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Agency name is required';
    if (v.length < 3) return 'Agency name must be at least 3 characters';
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

  String? validateAddress(String? value) {
    // Address is optional
    final v = (value ?? '').trim();
    if (v.isNotEmpty && v.length < 5) {
      return 'Enter a valid address';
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
    print('🚀 AGENCY SIGNUP SUBMIT CALLED');
    print('Current state - Email: ${state.email}, Agency: ${state.agencyName}');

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
      print('  - Agency Name: ${state.agencyName.trim()}');
      print(
        '  - Phone: ${state.phone.trim().isEmpty ? "null" : state.phone.trim()}',
      );
      print(
        '  - Address: ${state.address.trim().isEmpty ? "null" : state.address.trim()}',
      );
      print('  - Role: agency (default)');

      // Call repository to signup with all agency user data
      final userId = await _userRepository.signup(
        firstName: state.firstName.trim(),
        lastName: state.lastName.trim(),
        email: state.email.trim(),
        password: state.password.trim(),
        agencyName: state.agencyName.trim(),
        phone: state.phone.trim().isEmpty ? null : state.phone.trim(),
        address: state.address.trim().isEmpty ? null : state.address.trim(),
      );

      print('✅ SUCCESS: Agency user created with ID: $userId');

      // Save the session with UUID
      SessionService.setCurrentUserId(userId);
      SessionService.setCurrentUserEmail(state.email.trim());

      // Save credentials if remember me is checked
      if (state.rememberMe) {
        await _credentialsService.saveCredentials(
          email: state.email.trim(),
          password: state.password.trim(),
        );
      } else {
        await _credentialsService.clearCredentials();
      }

      emit(state.copyWith({'isSubmitting': false, 'ok': true}));
    } catch (e, st) {
      print('❌ ERROR during signup: $e');
      print('Stack trace: $st');

      String errorMessage = e.toString();
      String? emailError;

      if (errorMessage.contains('Email already exists')) {
        emailError = 'This email is already registered';
        errorMessage = 'Email already exists';
      }

      emit(
        state.copyWith({
          'isSubmitting': false,
          'ok': false,
          'errorMessage': errorMessage,
          'emailError': emailError,
        }),
      );

      // Trigger form validation to show the email error
      if (emailError != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          formKey.currentState?.validate();
        });
      }
    }
  }

  void resetSubmission() {
    emit(state.copyWith({'ok': false, 'errorMessage': '', 'emailError': null}));
  }
}
