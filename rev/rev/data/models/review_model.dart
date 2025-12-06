/// Review Model
class ReviewModel {
  final int? id;
  final int reservationId;
  final int customerId;
  final int rating;
  final String? comment;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ReviewModel({
    this.id,
    required this.reservationId,
    required this.customerId,
    required this.rating,
    this.comment,
    this.createdAt,
    this.updatedAt,
  });

  /// Convert from Map (database row)
  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] as int?,
      reservationId: map['reservation_id'] as int,
      customerId: map['customer_id'] as int,
      rating: map['rating'] as int,
      comment: map['comment'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  /// Convert to Map (for database insertion)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'reservation_id': reservationId,
      'customer_id': customerId,
      'rating': rating,
      if (comment != null) 'comment': comment,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  ReviewModel copyWith({
    int? id,
    int? reservationId,
    int? customerId,
    int? rating,
    String? comment,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      reservationId: reservationId ?? this.reservationId,
      customerId: customerId ?? this.customerId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

