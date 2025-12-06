import '../domain/entities/rental.dart';

class RentalState {
  final List<Rental> rentals;
  final Set<String> favorites;

  const RentalState({
    required this.rentals,
    required this.favorites,
  });

  RentalState copyWith({
    List<Rental>? rentals,
    Set<String>? favorites,
  }) {
    return RentalState(
      rentals: rentals ?? this.rentals,
      favorites: favorites ?? this.favorites,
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
        other.favorites.toString() == favorites.toString();
  }

  @override
  int get hashCode => rentals.length.hashCode ^ favorites.hashCode;
}

