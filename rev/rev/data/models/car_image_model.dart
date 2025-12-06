/// Car Image Model
class CarImageModel {
  final int? id;
  final int carId;
  final String imageUrl;
  final bool isMain;
  final int position;
  final DateTime? createdAt;

  CarImageModel({
    this.id,
    required this.carId,
    required this.imageUrl,
    this.isMain = false,
    this.position = 0,
    this.createdAt,
  });

  /// Convert from Map (database row)
  factory CarImageModel.fromMap(Map<String, dynamic> map) {
    return CarImageModel(
      id: map['id'] as int?,
      carId: map['car_id'] as int,
      imageUrl: map['image_url'] as String,
      isMain: (map['is_main'] as int? ?? 0) == 1,
      position: map['position'] as int? ?? 0,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
    );
  }

  /// Convert to Map (for database insertion)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'car_id': carId,
      'image_url': imageUrl,
      'is_main': isMain ? 1 : 0,
      'position': position,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  CarImageModel copyWith({
    int? id,
    int? carId,
    String? imageUrl,
    bool? isMain,
    int? position,
    DateTime? createdAt,
  }) {
    return CarImageModel(
      id: id ?? this.id,
      carId: carId ?? this.carId,
      imageUrl: imageUrl ?? this.imageUrl,
      isMain: isMain ?? this.isMain,
      position: position ?? this.position,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

