import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/entities/rental.dart';
import 'rental_state.dart';

class RentalCubit extends Cubit<RentalState> {
  RentalCubit()
      : super(const RentalState(
          rentals: [],
          favorites: {},
        ));

  bool isFavorite(String rentalId) => state.isFavorite(rentalId);

  void toggleFavorite(String rentalId) {
    final newFavorites = Set<String>.from(state.favorites);
    if (newFavorites.contains(rentalId)) {
      newFavorites.remove(rentalId);
    } else {
      newFavorites.add(rentalId);
    }
    emit(state.copyWith(favorites: newFavorites));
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

  List<Rental> getFavoriteRentals() {
    return state.rentals
        .where((rental) => state.favorites.contains(rental.id))
        .toList();
  }
}

