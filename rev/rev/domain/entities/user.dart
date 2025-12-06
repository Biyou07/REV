class User {
  final String id;
  final String name;
  final String email;
  final String? profileImageUrl;
  final String? theme;
  final String? language;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.profileImageUrl,
    this.theme,
    this.language,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? profileImageUrl,
    String? theme,
    String? language,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      theme: theme ?? this.theme,
      language: language ?? this.language,
    );
  }
}

