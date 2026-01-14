import 'package:equatable/equatable.dart';

class SignUpState extends Equatable {
  final String email;
  final String firstName;
  final String lastName;
  final String agencyName;
  final String phone;
  final String address;
  final String password;
  final String confirmPassword;
  final bool isSubmitting;
  final bool ok;
  final String errorMessage;
  final String? emailError;
  final bool rememberMe;

  const SignUpState({
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.agencyName,
    required this.phone,
    required this.address,
    required this.password,
    required this.confirmPassword,
    required this.isSubmitting,
    required this.ok,
    required this.errorMessage,
    this.emailError,
    this.rememberMe = false,
  });

  @override
  List<Object?> get props => [
        email,
        firstName,
        lastName,
        agencyName,
        phone,
        address,
        password,
        confirmPassword,
        isSubmitting,
        ok,
        errorMessage,
        emailError,
        rememberMe,
      ];

  factory SignUpState.initial() {
    return const SignUpState(
      email: '',
      firstName: '',
      lastName: '',
      agencyName: '',
      phone: '',
      address: '',
      password: '',
      confirmPassword: '',
      isSubmitting: false,
      ok: false,
      errorMessage: '',
      emailError: null,
      rememberMe: false,
    );
  }

  SignUpState copyWith(Map<String, dynamic> updates) {
    return SignUpState(
      email: updates['email'] ?? email,
      firstName: updates['firstName'] ?? firstName,
      lastName: updates['lastName'] ?? lastName,
      agencyName: updates['agencyName'] ?? agencyName,
      phone: updates['phone'] ?? phone,
      address: updates['address'] ?? address,
      password: updates['password'] ?? password,
      confirmPassword: updates['confirmPassword'] ?? confirmPassword,
      isSubmitting: updates['isSubmitting'] ?? isSubmitting,
      ok: updates['ok'] ?? ok,
      errorMessage: updates['errorMessage'] ?? errorMessage,
      emailError: updates.containsKey('emailError')
          ? updates['emailError']
          : emailError,
      rememberMe: updates['rememberMe'] ?? rememberMe,
    );
  }
}
