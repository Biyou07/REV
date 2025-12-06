import '../../../data/models/car_model.dart';

class CarDetailsState {
  final CarDetails? carDetails;
  final bool isLoading;
  final String? error;
  final int currentImageIndex;
  final bool isFavorite;
  final bool isLoading;
  final String? error;

  const CarDetailsState({
    this.carDetails,
    this.isLoading = false,
    this.error,
    this.currentImageIndex = 0,
    this.isFavorite = false,
  });

  CarDetailsState copyWith({
    CarDetails? carDetails,
    bool? isLoading,
    String? error,
    int? currentImageIndex,
    bool? isFavorite,
    bool? isLoading,
    String? error,
  }) {
    return CarDetailsState(
      carDetails: carDetails ?? this.carDetails,
      isLoading: isLoading ?? this.isLoading,
      error: error,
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
        other.carDetails == carDetails &&
        other.isLoading == isLoading &&
        other.error == error &&
        other.currentImageIndex == currentImageIndex &&
        other.isFavorite == isFavorite &&
        other.isLoading == isLoading;
  }

  @override
  int get hashCode =>
      carDetails.hashCode ^
      isLoading.hashCode ^
      error.hashCode ^
      currentImageIndex.hashCode ^
      isFavorite.hashCode;
}
