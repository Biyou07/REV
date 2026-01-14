import '../../data/models/user_model.dart';

class LoginState {
  final Map<String, dynamic> data;

  const LoginState({
    required this.data,
  });

  // Getters
  bool get isSubmitting => data['isSubmitting'] ?? false;
  String get email => data['email'] ?? '';
  String get password => data['password'] ?? '';
  bool get ok => data['ok'] ?? false;
  String? get errorMessage => data['errorMessage'];
  String? get passwordError => data['passwordError'];
  UserModel? get user => data['user'];
  bool get rememberMe => data['rememberMe'] ?? false;

  // CopyWith
  LoginState copyWith(Map<String, dynamic> newData) {
    return LoginState(
      data: {...data, ...newData},
    );
  }

  // Initial state
  factory LoginState.initial() {
    return LoginState(
      data: {
        'isSubmitting': false,
        'email': '',
        'password': '',
        'ok': false,
        'errorMessage': '',
        'passwordError': null,
        'user': null,
        'rememberMe': false,
      },
    );
  }

  // Equality override
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LoginState && other.data.toString() == data.toString();
  }

  @override
  int get hashCode => data.toString().hashCode;
}