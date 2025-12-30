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
  final String? profileImageUrl;

  UserSnapshot({
    required this.userId,
    required this.fullName,
    required this.phone,
    this.email,
    this.profileImageUrl,
  });

  factory UserSnapshot.fromJson(Map<String, dynamic> json) {
    return UserSnapshot(
      userId: json['userId'] as String,
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'fullName': fullName,
      'phone': phone,
      'email': email,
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

enum RequestStatus { pending, approved, rejected, cancelled, completed }

extension RequestStatusExtension on RequestStatus {
  String get displayName {
    switch (this) {
      case RequestStatus.pending:
        return 'Pending';
      case RequestStatus.approved:
        return 'Approved';
      case RequestStatus.rejected:
        return 'Rejected';
      case RequestStatus.cancelled:
        return 'Cancelled';
      case RequestStatus.completed:
        return 'Completed';
    }
  }

  bool get canApprove => this == RequestStatus.pending;
  bool get canReject => this == RequestStatus.pending;
  bool get canCancel =>
      this == RequestStatus.pending || this == RequestStatus.approved;
  bool get canComplete => this == RequestStatus.approved;
}
