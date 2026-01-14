import 'package:equatable/equatable.dart';

class LoginState extends Equatable {
  final String email;
  final String password;
  final bool isSubmitting;
  final bool ok;
  final String errorMessage;
  final String? passwordError;
  final bool rememberMe;

  const LoginState({
    required this.email,
    required this.password,
    required this.isSubmitting,
    required this.ok,
    required this.errorMessage,
    this.passwordError,
    this.rememberMe = false,
  });

  @override
  List<Object?> get props => [
        email,
        password,
        isSubmitting,
        ok,
        errorMessage,
        passwordError,
        rememberMe,
      ];

  factory LoginState.initial() {
    return const LoginState(
      email: '',
      password: '',
      isSubmitting: false,
      ok: false,
      errorMessage: '',
      passwordError: null,
      rememberMe: false,
    );
  }

  LoginState copyWith(Map<String, dynamic> updates) {
    return LoginState(
      email: updates['email'] ?? email,
      password: updates['password'] ?? password,
      isSubmitting: updates['isSubmitting'] ?? isSubmitting,
      ok: updates['ok'] ?? ok,
      errorMessage: updates['errorMessage'] ?? errorMessage,
      passwordError: updates.containsKey('passwordError')
          ? updates['passwordError']
          : passwordError,
      rememberMe: updates['rememberMe'] ?? rememberMe,
    );
  }
}
