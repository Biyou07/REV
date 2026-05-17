class SignUpState {
  final Map<String, dynamic> data;

  const SignUpState({required this.data});

  // Getters
  String get email => data['email'] ?? '';
  String get firstName => data['firstName'] ?? '';
  String get lastName => data['lastName'] ?? '';
  String get phone => data['phone'] ?? '';
  String get licenseNumber => data['licenseNumber'] ?? '';
  String get password => data['password'] ?? '';
  String get confirmPassword => data['confirmPassword'] ?? '';

  bool get isSubmitting => data['isSubmitting'] ?? false;
  bool get ok => data['ok'] ?? false;
  String? get emailError => data['emailError'];
  String? get licenseError => data['licenseError'];
  bool get rememberMe => data['rememberMe'] ?? false;

  // CopyWith
  SignUpState copyWith(Map<String, dynamic> newData) {
    return SignUpState(
      data: {...data, ...newData},
    );
  }

  // Initial state
  factory SignUpState.initial() {
    return SignUpState(
      data: {
        'email': '',
        'firstName': '',
        'lastName': '',
        'phone': '',
        'licenseNumber': '',
        'password': '',
        'confirmPassword': '',
        'isSubmitting': false,
        'ok': false,
        'emailError': null,
        'licenseError': null,
        'rememberMe': false,
      },
    );
  }

  // Equality override
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SignUpState && other.data.toString() == data.toString();
  }

  @override
  int get hashCode => data.toString().hashCode;
}
