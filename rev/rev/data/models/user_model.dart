/// User Model
class UserModel {
  final int? id;
  final String firstName;
  final String email;
  final String theme;
  final String language;
  final String passwordHash;

  UserModel({
    this.id,
    required this.firstName,
    required this.email,
    this.theme = "Dark",
    this.language = "en",
    required this.passwordHash,
  });

  /// Convert from Map (database row)
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      firstName: map['first_name'] as String,
      email: map['email'] as String,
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
      'email': email,
      'theme': theme,
      'language': language,
      'password_hash': passwordHash,
    };
  }

  /// Create a copy with updated fields
  UserModel copyWith({
    int? id,
    String? firstName,
    String? email,
    String? theme,
    String? language,
    String? passwordHash,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      email: email ?? this.email,
      theme: theme ?? this.theme,
      language: language ?? this.language,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }
}