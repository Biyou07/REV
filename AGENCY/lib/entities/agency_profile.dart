class AgencyProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final double averageRating;
  final int reviewsCount;
  final String? imageUrl;
  final String? licenseNumber;

  AgencyProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    this.averageRating = 0.0,
    this.reviewsCount = 0,
    this.imageUrl,
    this.licenseNumber,
  });

  factory AgencyProfile.fromJson(Map<String, dynamic> json) {
    return AgencyProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: json['reviews_count'] as int? ?? 0,
      imageUrl: json['image_url'] as String?,
      licenseNumber: json['license_number'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'average_rating': averageRating,
      'reviews_count': reviewsCount,
      'image_url': imageUrl,
      'license_number': licenseNumber,
    };
  }

  AgencyProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    double? averageRating,
    int? reviewsCount,
    String? imageUrl,
    String? licenseNumber,
  }) {
    return AgencyProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      averageRating: averageRating ?? this.averageRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      imageUrl: imageUrl ?? this.imageUrl,
      licenseNumber: licenseNumber ?? this.licenseNumber,
    );
  }
}
