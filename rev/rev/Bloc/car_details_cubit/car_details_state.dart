import '../../../data/models/car_model.dart';
import '../../../data/models/car_image_model.dart';

class CarDetailsState {
  final CarDetails? car;
  final List<CarImageModel> images;
  final int currentImageIndex;
  final bool isFavorite;
  final bool isLoading;
  final String? error;

  const CarDetailsState({
    this.car,
    this.images = const [],
    this.currentImageIndex = 0,
    this.isFavorite = false,
    this.isLoading = false,
    this.error,
  });

  CarDetailsState copyWith({
    CarDetails? car,
    List<CarImageModel>? images,
    int? currentImageIndex,
    bool? isFavorite,
    bool? isLoading,
    String? error,
  }) {
    return CarDetailsState(
      car: car ?? this.car,
      images: images ?? this.images,
      currentImageIndex: currentImageIndex ?? this.currentImageIndex,
      isFavorite: isFavorite ?? this.isFavorite,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CarDetailsState &&
        other.car?.id == car?.id &&
        other.currentImageIndex == currentImageIndex &&
        other.isFavorite == isFavorite &&
        other.isLoading == isLoading;
  }

  @override
  int get hashCode =>
      car?.id.hashCode ?? 0 ^
      currentImageIndex.hashCode ^
      isFavorite.hashCode ^
      isLoading.hashCode;
}

