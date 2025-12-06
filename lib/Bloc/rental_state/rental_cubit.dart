import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/rental.dart';
import '../../data/repos/rentals_repository.dart';
import '../../data/services/session_service.dart';
import 'rental_state.dart';

class RentalCubit extends Cubit<RentalState> {
  final RentalsRepository _rentalsRepository = RentalsRepository();

  RentalCubit()
      : super(const RentalState(
          rentals: [],
          favorites: {},
        )) {
    // Load rentals from database on initialization
    _loadRentalsFromDatabase();
  }

  /// Load rentals from database
  Future<void> _loadRentalsFromDatabase() async {
    try {
      final userId = SessionService.getCurrentUserId();
      if (userId == null) return; // No user logged in
      
      final rentals = await _rentalsRepository.getRentals(userId);
      emit(state.copyWith(rentals: rentals));
    } catch (e) {
      print('Error loading rentals: $e');
    }
  }

  /// Check if car is favorited
  bool isFavorite(int rentalId) => state.isFavorite(rentalId);

  /// Toggle favorite for a car
  void toggleFavorite(int carId, {Rental? rental}) {
    final newFavorites = Set<int>.from(state.favorites);
    final newFavoriteRentals = List<Rental>.from(state.favoriteRentals);

    if (newFavorites.contains(carId)) {
      // Remove from favorites
      newFavorites.remove(carId);
      newFavoriteRentals.removeWhere((r) => r.carId == carId);
    } else {
      // Add to favorites
      newFavorites.add(carId);
      if (rental != null && !newFavoriteRentals.any((r) => r.carId == carId)) {
        newFavoriteRentals.add(rental);
      }
    }
    emit(state.copyWith(
      favorites: newFavorites,
      favoriteRentals: newFavoriteRentals,
    ));
  }

  /// Delete a rental (also from database)
  Future<void> deleteRental(int id) async {
    try {
      await _rentalsRepository.deleteRental(id);
      final newRentals = List<Rental>.from(state.rentals)
        ..removeWhere((rental) => rental.id == id);
      emit(state.copyWith(rentals: newRentals));
    } catch (e) {
      print('Error deleting rental: $e');
    }
  }

  /// Get rental by ID
  Rental? getRentalById(int id) => state.getRentalById(id);

  /// Modify rental
  Future<void> modifyRental(int id, Rental updatedRental) async {
    final newRentals = List<Rental>.from(state.rentals);
    final index = newRentals.indexWhere((rental) => rental.id == id);
    if (index != -1) {
      newRentals[index] = updatedRental;
      emit(state.copyWith(rentals: newRentals));
      // TODO: Add update method to repository
    }
  }

  /// Add rental (also saves to database)
  Future<void> addRental(Rental rental) async {
    try {
      // Save to database
      await _rentalsRepository.addRental(
        userId: rental.userId,
        carId: rental.carId,
        startDate: rental.startDate,
        endDate: rental.endDate,
        price: rental.price,
        status: Rental.statusToString(rental.status),
        pickupLocation: rental.pickupLocation,
        dropoffLocation: rental.dropoffLocation,
      );
      
      // Reload from database to get the actual ID
      await _loadRentalsFromDatabase();
    } catch (e) {
      print('Error adding rental: $e');
    }
  }

  /// Reload rentals from database
  Future<void> refreshRentals() async {
    await _loadRentalsFromDatabase();
  }
}
