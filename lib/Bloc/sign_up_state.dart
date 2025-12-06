class SignUpState {
  final Map<String, dynamic> data;

  const SignUpState({
    required this.data,
  });

  bool get isSubmitting => data['isSubmitting'] ?? false;
  String get email => data['email'] ?? '';
  String get password => data['password'] ?? '';
  String get validatedPassword => data['validated_password'] ?? '';
  bool get ok => data['ok'] ?? false;
  String get name => data['name'] ?? '';
  String get lastName => data['lastName'] ?? '';
  String get phoneNumber => data['phoneNumber'] ?? '';
  String get licenseNumber => data['licenseNumber'] ?? '';
  String get confirmPassword => data['confirmPassword'] ?? '';

  SignUpState copyWith(Map<String, dynamic> newData) {
    return SignUpState(
      data: {...data, ...newData},
    );
  }

  factory SignUpState.initial() {
    return SignUpState(
      data: {
        'isSubmitting': false,
        'email': '',
        'password': '',
        'validated_password': '',
        'ok': false,
        'name': '',
        'lastName': '',
        'phoneNumber': '',
        'licenseNumber': '',
        'confirmPassword': '',
      },
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SignUpState && other.data.toString() == data.toString();
  }

  @override
  int get hashCode => data.toString().hashCode;
}
