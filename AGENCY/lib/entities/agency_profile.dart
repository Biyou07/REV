class AgencyProfile {
  final String id;
  final String firstName;
  final String lastName;
  final String agencyName;
  final String email;
  final String phone;
  final String address;
  final double averageRating;
  final int reviewsCount;

  AgencyProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.agencyName,
    required this.email,
    required this.phone,
    required this.address,
    this.averageRating = 0.0,
    this.reviewsCount = 0,
  });

  String get initials {
    final first = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final last = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$first$last';
  }

  String get fullName => '$firstName $lastName';

  factory AgencyProfile.fromJson(Map<String, dynamic> json) {
    return AgencyProfile(
      id: json['id'] as String,
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      agencyName:
          json['agency_name'] as String? ?? json['name'] as String? ?? '',
      email: json['email'] as String,
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: json['reviews_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'agency_name': agencyName,
      'email': email,
      'phone': phone,
      'address': address,
      'average_rating': averageRating,
      'reviews_count': reviewsCount,
    };
  }

  AgencyProfile copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? agencyName,
    String? email,
    String? phone,
    String? address,
    double? averageRating,
    int? reviewsCount,
  }) {
    return AgencyProfile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      agencyName: agencyName ?? this.agencyName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      averageRating: averageRating ?? this.averageRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
    );
  }
}
