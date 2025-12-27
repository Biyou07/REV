/// User entity for agency side
class AgencyUser {
  final int? id;
  final String email;
  final String agencyName;
  final String password;

  AgencyUser({
    this.id,
    required this.email,
    required this.agencyName,
    required this.password,
  });

  /// Convert from map (e.g., database result)
  factory AgencyUser.fromMap(Map<String, dynamic> map) {
    return AgencyUser(
      id: map['id'] as int?,
      email: map['email'] as String,
      agencyName: map['agency_name'] as String,
      password: map['password'] as String,
    );
  }

  /// Convert to map for database operations
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'email': email,
      'agency_name': agencyName,
      'password': password,
    };
  }

  /// Copy with method for creating modified copies
  AgencyUser copyWith({
    int? id,
    String? email,
    String? agencyName,
    String? password,
  }) {
    return AgencyUser(
      id: id ?? this.id,
      email: email ?? this.email,
      agencyName: agencyName ?? this.agencyName,
      password: password ?? this.password,
    );
  }
}
