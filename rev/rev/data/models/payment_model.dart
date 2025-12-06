/// Payment Model
class PaymentModel {
  final int? id;
  final int reservationId;
  final double amount;
  final String paymentMethod;
  final String status;
  final String? transactionId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PaymentModel({
    this.id,
    required this.reservationId,
    required this.amount,
    required this.paymentMethod,
    this.status = 'pending',
    this.transactionId,
    this.createdAt,
    this.updatedAt,
  });

  /// Convert from Map (database row)
  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'] as int?,
      reservationId: map['reservation_id'] as int,
      amount: (map['amount'] as num).toDouble(),
      paymentMethod: map['payment_method'] as String,
      status: map['status'] as String? ?? 'pending',
      transactionId: map['transaction_id'] as String?,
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
      'amount': amount,
      'payment_method': paymentMethod,
      'status': status,
      if (transactionId != null) 'transaction_id': transactionId,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  PaymentModel copyWith({
    int? id,
    int? reservationId,
    double? amount,
    String? paymentMethod,
    String? status,
    String? transactionId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      reservationId: reservationId ?? this.reservationId,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      transactionId: transactionId ?? this.transactionId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

