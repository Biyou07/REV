import '../../domain/entities/rental.dart';

class RentalState {
  final List<Rental> rentals;
  final Set<String> favorites;
  final List<Rental> favoriteRentals;

  const RentalState({
    required this.rentals,
    required this.favorites,
    this.favoriteRentals = const [],
  });

  RentalState copyWith({
    List<Rental>? rentals,
    Set<String>? favorites,
    List<Rental>? favoriteRentals,
  }) {
    return RentalState(
      rentals: rentals ?? this.rentals,
      favorites: favorites ?? this.favorites,
      favoriteRentals: favoriteRentals ?? this.favoriteRentals,
    );
  }

  bool isFavorite(String rentalId) => favorites.contains(rentalId);

  Rental? getRentalById(String id) {
    try {
      return rentals.firstWhere((rental) => rental.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RentalState &&
        other.rentals.length == rentals.length &&
        other.favorites.length == favorites.length &&
        other.favorites.toString() == favorites.toString() &&
        other.favoriteRentals.length == favoriteRentals.length;
  }

  @override
  int get hashCode =>
      rentals.length.hashCode ^
      favorites.hashCode ^
      favoriteRentals.length.hashCode;
}

