import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/rental.dart';
import 'rental_state.dart';

class RentalCubit extends Cubit<RentalState> {
  RentalCubit()
      : super(const RentalState(
          rentals: [],
          favorites: {},
        ));

  bool isFavorite(String rentalId) => state.isFavorite(rentalId);

  void toggleFavorite(String rentalId, {Rental? rental}) {
    final newFavorites = Set<String>.from(state.favorites);
    final newFavoriteRentals = List<Rental>.from(state.favoriteRentals);

    if (newFavorites.contains(rentalId)) {
      // Remove from favorites
      newFavorites.remove(rentalId);
      newFavoriteRentals.removeWhere((r) => r.id == rentalId);
    } else {
      // Add to favorites
      newFavorites.add(rentalId);
      if (rental != null && !newFavoriteRentals.any((r) => r.id == rentalId)) {
        newFavoriteRentals.add(rental);
      }
    }
    emit(state.copyWith(
      favorites: newFavorites,
      favoriteRentals: newFavoriteRentals,
    ));
  }

  void deleteRental(String id) {
    final newRentals = List<Rental>.from(state.rentals)
      ..removeWhere((rental) => rental.id == id);
    emit(state.copyWith(rentals: newRentals));
  }

  Rental? getRentalById(String id) => state.getRentalById(id);

  void modifyRental(String id, Rental updatedRental) {
    final newRentals = List<Rental>.from(state.rentals);
    final index = newRentals.indexWhere((rental) => rental.id == id);
    if (index != -1) {
      newRentals[index] = updatedRental;
      emit(state.copyWith(rentals: newRentals));
    }
  }

  void addRental(Rental rental) {
    final newRentals = List<Rental>.from(state.rentals)..add(rental);
    emit(state.copyWith(rentals: newRentals));
  }
}

