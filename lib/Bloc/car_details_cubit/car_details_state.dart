import '../../../domain/entities/rental.dart';

class CarDetailsState {
  final Rental rental;
  final int currentImageIndex;
  final bool isFavorite;

  const CarDetailsState({
    required this.rental,
    required this.currentImageIndex,
    required this.isFavorite,
  });

  CarDetailsState copyWith({
    Rental? rental,
    int? currentImageIndex,
    bool? isFavorite,
  }) {
    return CarDetailsState(
      rental: rental ?? this.rental,
      currentImageIndex: currentImageIndex ?? this.currentImageIndex,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CarDetailsState &&
        other.rental == rental &&
        other.currentImageIndex == currentImageIndex &&
        other.isFavorite == isFavorite;
  }

  @override
  int get hashCode =>
      rental.hashCode ^ currentImageIndex.hashCode ^ isFavorite.hashCode;
}

