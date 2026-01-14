import 'dart:convert';

class RentalRequest {
  final String requestId;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserSnapshot user;
  final Map<String, dynamic> car;
  final RentalInfo rentalInfo;
  final String? rejectionReason;

  RentalRequest({
    required this.requestId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
    required this.car,
    required this.rentalInfo,
    this.rejectionReason,
  });

  factory RentalRequest.fromJson(Map<String, dynamic> json) {
    // Determine main image: prefer `car_image`, fallback to `car_images` array
    String? mainImage;
    try {
      if (json['car_image'] != null) {
        mainImage = json['car_image'] as String?;
      } else if (json['car_images'] != null) {
        final imgs = json['car_images'] as List<dynamic>;
        // Find is_main == true first
        final main = imgs.firstWhere(
          (e) => (e['is_main'] == true) || (e['isMain'] == true),
          orElse: () => imgs.isNotEmpty ? imgs[0] : null,
        );
        if (main != null)
          mainImage = (main['image_url'] ?? main['imageUrl'])?.toString();
      }
    } catch (_) {
      mainImage = null;
    }

    return RentalRequest(
      requestId: json['requestId'] as String,
      status: RequestStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => RequestStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      user: UserSnapshot.fromJson(json['user'] as Map<String, dynamic>),
      car: json['car'] as Map<String, dynamic>,
      rentalInfo: RentalInfo.fromJson(
        json['rentalInfo'] as Map<String, dynamic>,
      ),
      rejectionReason: json['rejectionReason'] as String?,
    );
  }

  /// Factory constructor from backend API response
  factory RentalRequest.fromBackendJson(Map<String, dynamic> json) {
    // Map backend status to our enum
    String statusStr = (json['status'] as String).toLowerCase();
    RequestStatus status;
    switch (statusStr) {
      case 'pending_approval':
        status = RequestStatus.pending;
        break;
      case 'reserved':
        status = RequestStatus.reserved;
        break;
      case 'rented':
        status = RequestStatus.rented;
        break;
        break;
      case 'approved':
        status = RequestStatus.approved;
        break;
      case 'rejected':
        status = RequestStatus.rejected;
        break;
      case 'cancelled':
        status = RequestStatus.cancelled;
        break;
      case 'completed':
        status = RequestStatus.completed;
        break;
      case 'active':
        status = RequestStatus.active;
        break;
      default:
        status = RequestStatus.pending;
    }

    // Calculate duration in days
    final startDate = DateTime.parse(json['start_date'] as String);
    final endDate = DateTime.parse(json['end_date'] as String);
    final durationDays = endDate.difference(startDate).inDays + 1;

    // Determine main image for backend payloads (prefer `car_image`, fallback to `car_images` list)
    String? mainImage;
    try {
      if (json['car_image'] != null) {
        mainImage = json['car_image'] as String?;
      } else if (json['car_images'] != null) {
        final imgs = json['car_images'] as List<dynamic>;
        final main = imgs.firstWhere(
          (e) => (e['is_main'] == true) || (e['isMain'] == true),
          orElse: () => imgs.isNotEmpty ? imgs[0] : null,
        );
        if (main != null)
          mainImage = (main['image_url'] ?? main['imageUrl'])?.toString();
      }
    } catch (_) {
      mainImage = null;
    }

    return RentalRequest(
      requestId: json['id'] as String,
      status: status,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      user: UserSnapshot(
        userId: json['customer_id'] as String,
        fullName:
            '${json['customer_first_name']} ${json['customer_last_name']}',
        phone: json['customer_phone'] as String? ?? '',
        email: json['customer_email'] as String?,
        licenseNumber: json['customer_license_number'] as String?,
        profileImageUrl: null,
      ),
      car: {
        'id': json['car_id'],
        'name': '${json['brand']} ${json['model']}',
        'type': json['category'],
        'year': json['year'],
        'licensePlate': json['license_plate'],
        'image': mainImage ?? json['car_image'],
        // Provide `imageUrl` key for UI compatibility
        'imageUrl': mainImage ?? (json['car_image'] as String?),
        // include raw car_images list if available for later use
        'images': json['car_images'] ?? null,
      },
      rentalInfo: RentalInfo(
        startDate: startDate,
        endDate: endDate,
        durationDays: durationDays,
        totalPrice: (() {
          final v = json['total_price'];
          if (v is num) return v.toInt();
          if (v is String) {
            final cleaned = v.replaceAll(',', '');
            final d = double.tryParse(cleaned);
            if (d != null) return d.toInt();
          }
          return 0;
        })(),
        pickupLocation: json['pickup_location'] as String? ?? 'Not specified',
        dropoffLocation: json['return_location'] as String? ?? 'Not specified',
      ),
      rejectionReason: null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'requestId': requestId,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'user': user.toJson(),
      'car': car,
      'rentalInfo': rentalInfo.toJson(),
      'rejectionReason': rejectionReason,
    };
  }

  RentalRequest copyWith({
    String? requestId,
    RequestStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserSnapshot? user,
    Map<String, dynamic>? car,
    RentalInfo? rentalInfo,
    String? rejectionReason,
  }) {
    return RentalRequest(
      requestId: requestId ?? this.requestId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
      car: car ?? this.car,
      rentalInfo: rentalInfo ?? this.rentalInfo,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}

class UserSnapshot {
  final String userId;
  final String fullName;
  final String phone;
  final String? email;
  final String? licenseNumber;
  final String? profileImageUrl;

  UserSnapshot({
    required this.userId,
    required this.fullName,
    required this.phone,
    this.email,
    this.licenseNumber,
    this.profileImageUrl,
  });

  factory UserSnapshot.fromJson(Map<String, dynamic> json) {
    return UserSnapshot(
      userId: json['userId'] as String,
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'licenseNumber': licenseNumber,
      'profileImageUrl': profileImageUrl,
    };
  }
}

class RentalInfo {
  final DateTime startDate;
  final DateTime endDate;
  final int durationDays;
  final int totalPrice;
  final String pickupLocation;
  final String dropoffLocation;

  RentalInfo({
    required this.startDate,
    required this.endDate,
    required this.durationDays,
    required this.totalPrice,
    required this.pickupLocation,
    required this.dropoffLocation,
  });

  factory RentalInfo.fromJson(Map<String, dynamic> json) {
    return RentalInfo(
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      durationDays: json['durationDays'] as int,
      totalPrice: json['totalPrice'] as int,
      pickupLocation: json['pickupLocation'] as String,
      dropoffLocation: json['dropoffLocation'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'durationDays': durationDays,
      'totalPrice': totalPrice,
      'pickupLocation': pickupLocation,
      'dropoffLocation': dropoffLocation,
    };
  }
}

enum RequestStatus {
  pending,
  approved,
  reserved,
  rented,
  rejected,
  cancelled,
  completed,
  active,
}

extension RequestStatusExtension on RequestStatus {
  String get displayName {
    switch (this) {
      case RequestStatus.pending:
        return 'Pending';
      case RequestStatus.approved:
        return 'Approved';
      case RequestStatus.reserved:
        return 'Reserved';
      case RequestStatus.rented:
        return 'Rented';
      case RequestStatus.rejected:
        return 'Rejected';
      case RequestStatus.cancelled:
        return 'Cancelled';
      case RequestStatus.completed:
        return 'Completed';
      case RequestStatus.active:
        return 'Active';
    }
  }

  bool get canApprove => this == RequestStatus.pending;
  bool get canReject => this == RequestStatus.pending;
  bool get canCancel =>
      this == RequestStatus.pending ||
      this == RequestStatus.approved ||
      this == RequestStatus.active ||
      this == RequestStatus.rented;
  // Allow completing when rental is active or rented
  bool get canComplete =>
      this == RequestStatus.active || this == RequestStatus.rented;
}
