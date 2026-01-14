import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/auth/user_repository.dart';
import '../../data/services/session_service.dart';
import '../../data/services/credentials_service.dart';
import '../../data/services/fcm_notification_service.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final UserRepository _userRepository;
  final CredentialsService _credentialsService = CredentialsService();

  LoginCubit(this._userRepository) : super(LoginState.initial()) {
    _loadSavedCredentials();
  }

  /// ----------------------------
  /// Update Fields
  /// ----------------------------
  void updateEmail(String value) {
    emit(state.copyWith({'email': value, 'passwordError': null}));
  }

  void updatePassword(String value) {
    emit(state.copyWith({'password': value, 'passwordError': null}));
  }

  void updateRememberMe(bool value) {
    emit(state.copyWith({'rememberMe': value}));
  }

  /// Load saved credentials if remember me was enabled
  Future<void> _loadSavedCredentials() async {
    final credentials = await _credentialsService.loadCredentials();
    if (credentials != null) {
      emit(state.copyWith({
        'email': credentials['email'] ?? '',
        'password': credentials['password'] ?? '',
        'rememberMe': true,
      }));
    }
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
    print('🚀 LOGIN SUBMIT CALLED');
    print('Current state - Email: ${state.email}');

    final form = formKey.currentState;
    if (form == null) {
      print('❌ ERROR: Form key is null');
      return;
    }

    // Only check with database if fields aren't empty
    final email = state.email.trim();
    final password = state.password.trim();

    if (email.isEmpty || password.isEmpty) {
      print('⚠️ Empty fields, validating form');
      // Just validate the form for empty fields
      form.validate();
      return;
    }

    print('📋 Validating form...');
    // Validate form first
    if (!form.validate()) {
      print('❌ Form validation failed');
      return;
    }
    print('✅ Form validation passed');

    print('🔄 Setting isSubmitting to true');
    emit(state.copyWith({
      'isSubmitting': true,
      'errorMessage': '',
      'passwordError': null,
    }));

    try {
      print('📞 Calling repository login...');
      print('Data being sent:');
      print('  - Email: $email');

      // Call repository to login
      // Repository handles API communication and returns user ID on success
      final userId = await _userRepository.login(
        email: email,
        password: password,
      );

      print('✅ SUCCESS: User logged in with ID: $userId');

      // Save the session with UUID
      SessionService.setCurrentUserId(userId);
      SessionService.setCurrentUserEmail(email);

      // Update FCM token after successful login
      try {
        await FcmNotificationService().onUserLogin();
        print('✅ FCM: Token updated after login');
      } catch (e) {
        print('⚠️ FCM: Failed to update token after login: $e');
        // Don't fail login if FCM token update fails
      }

      // Save credentials if remember me is checked
      if (state.rememberMe) {
        await _credentialsService.saveCredentials(
          email: email,
          password: password,
        );
      } else {
        await _credentialsService.clearCredentials();
      }

      emit(state.copyWith({
        'isSubmitting': false,
        'ok': true,
        'passwordError': null,
      }));
    } catch (e, st) {
      print('❌ ERROR during login: $e');
      print('Stack trace: $st');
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
