import '../../data/models/car_model.dart';

class FavoritesState {
  final List<CarPreview> favorites;
  final bool isLoading;
  final String? error;
  final Set<String> favoriteCarIds; // For quick O(1) lookup

  const FavoritesState({
    this.favorites = const [],
    this.isLoading = false,
    this.error,
    this.favoriteCarIds = const {},
  });

  FavoritesState copyWith({
    List<CarPreview>? favorites,
    bool? isLoading,
    String? error,
    Set<String>? favoriteCarIds,
  }) {
    return FavoritesState(
      favorites: favorites ?? this.favorites,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      favoriteCarIds: favoriteCarIds ?? this.favoriteCarIds,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FavoritesState &&
        other.favorites == favorites &&
        other.isLoading == isLoading &&
        other.error == error &&
        other.favoriteCarIds == favoriteCarIds;
  }

  @override
  int get hashCode =>
      favorites.hashCode ^
      isLoading.hashCode ^
      error.hashCode ^
      favoriteCarIds.hashCode;
}
