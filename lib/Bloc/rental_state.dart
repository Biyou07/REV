import 'package:equatable/equatable.dart';
import '../domain/entities/rental.dart';

class RentalState extends Equatable {
  final List<Rental> rentals;
  final Set<String> favorites;
  final List<Rental> favoriteRentals; // Add this field
  final Rental? selectedRental;
  final int currentImageIndex;

  const RentalState({
    required this.rentals,
    required this.favorites,
    this.favoriteRentals = const [], // Add this with default empty list
    this.selectedRental,
    this.currentImageIndex = 0,
  });

  bool isFavorite(String rentalId) => favorites.contains(rentalId);

  Rental? getRentalById(String id) {
    try {
      return rentals.firstWhere((rental) => rental.id == id);
    } catch (e) {
      return null;
    }
  }

  RentalState copyWith({
    List<Rental>? rentals,
    Set<String>? favorites,
    List<Rental>? favoriteRentals, // Add this parameter
    Rental? selectedRental,
    int? currentImageIndex,
  }) {
    return RentalState(
      rentals: rentals ?? this.rentals,
      favorites: favorites ?? this.favorites,
      favoriteRentals: favoriteRentals ?? this.favoriteRentals, // Add this
      selectedRental: selectedRental ?? this.selectedRental,
      currentImageIndex: currentImageIndex ?? this.currentImageIndex,
    );
  }

  @override
  List<Object?> get props => [
        rentals,
        favorites,
        favoriteRentals, // Add this to props
        selectedRental,
        currentImageIndex,
      ];
}