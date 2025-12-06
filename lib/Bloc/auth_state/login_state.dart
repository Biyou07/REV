class LoginState {
  final Map<String, dynamic> data;

  const LoginState({
    required this.data,
  });

  bool get isSubmitting => data['isSubmitting'] ?? false;
  String get email => data['email'] ?? '';
  String get password => data['password'] ?? '';
  bool get ok => data['ok'] ?? false;

  LoginState copyWith(Map<String, dynamic> newData) {
    return LoginState(
      data: {...data, ...newData},
    );
  }

  factory LoginState.initial() {
    return LoginState(
      data: {
        'isSubmitting': false,
        'email': '',
        'password': '',
        'ok': false,
      },
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LoginState && other.data.toString() == data.toString();
  }

  @override
  int get hashCode => data.toString().hashCode;
}
