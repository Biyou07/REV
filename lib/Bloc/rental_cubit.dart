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
        if (rental != null) {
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

  List<Rental> getFavoriteRentals() {
    return state.favoriteRentals;
  }

  // Car details methods
  void selectRental(Rental rental) {
    emit(state.copyWith(
      selectedRental: rental,
      currentImageIndex: 0,
    ));
  }

  void changeImage(int index) {
    if (state.selectedRental != null) {
      emit(state.copyWith(currentImageIndex: index));
    }
  }

  void toggleSelectedFavorite() {
    if (state.selectedRental != null) {
      toggleFavorite(state.selectedRental!.id, rental: state.selectedRental);
    }
  }

  double calculateDailyRate() {
    if (state.selectedRental == null) return 0.0;
    final baseRatePerDay = state.selectedRental!.price / 1.12;
    final defaultDays = state.selectedRental!.endDate
        .difference(state.selectedRental!.startDate)
        .inDays;
    return defaultDays > 0
        ? baseRatePerDay / defaultDays
        : state.selectedRental!.price / 3;
  }

  Map<String, String> getCarSpecs() {
    return {
      'maxSpeed': '230 km/h',
      'seats': '5 seats',
      'airConditioned': 'yes',
      'fuelType': 'Gasoline',
    };
  }

  String getDescription() {
    return 'A modern and comfortable sedan equipped with air conditioning and a smooth automatic transmission. Perfect for city drives or long trips across Algeria. Reliable performance and excellent fuel efficiency make it ideal for daily rentals.';
  }

  String getFormattedPrice() {
    if (state.selectedRental == null) return '0.00 DA';
    return '${state.selectedRental!.price.toStringAsFixed(2)} DA';
  }
}
