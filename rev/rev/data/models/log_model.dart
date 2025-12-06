/// Log Model (Audit Trail)
class LogModel {
  final int? id;
  final int? userId;
  final String action;
  final String? entityType;
  final int? entityId;
  final String? details;
  final DateTime? createdAt;

  LogModel({
    this.id,
    this.userId,
    required this.action,
    this.entityType,
    this.entityId,
    this.details,
    this.createdAt,
  });

  /// Convert from Map (database row)
  factory LogModel.fromMap(Map<String, dynamic> map) {
    return LogModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int?,
      action: map['action'] as String,
      entityType: map['entity_type'] as String?,
      entityId: map['entity_id'] as int?,
      details: map['details'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
    );
  }

  /// Convert to Map (for database insertion)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      'action': action,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (details != null) 'details': details,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  LogModel copyWith({
    int? id,
    int? userId,
    String? action,
    String? entityType,
    int? entityId,
    String? details,
    DateTime? createdAt,
  }) {
    return LogModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      action: action ?? this.action,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      details: details ?? this.details,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

