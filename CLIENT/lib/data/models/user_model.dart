/// User Model
class UserModel {
  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String? licenseNumber;
  final String theme;
  final String language;
  final String passwordHash;

  UserModel({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.licenseNumber,
    this.theme = "Dark",
    this.language = "en",
    required this.passwordHash,
  });

  /// Convert from Map (database row)
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      firstName: map['first_name'] as String,
      lastName: map['last_name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String?,
      licenseNumber: map['license_number'] as String?,
      theme: map['theme'] as String? ?? "Dark",
      language: map['language'] as String? ?? "en",
      passwordHash: map['password_hash'] as String,
    );
  }

  /// Convert to Map (for database insertion)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone': phone,
      'license_number': licenseNumber,
      'theme': theme,
      'language': language,
      'password_hash': passwordHash,
    };
  }

  /// Create a copy with updated fields
  UserModel copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? licenseNumber,
    String? theme,
    String? language,
    String? passwordHash,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      theme: theme ?? this.theme,
      language: language ?? this.language,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }
}