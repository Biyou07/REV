import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/rentals_repository.dart';
import '../../domain/entities/rental.dart';
import 'rentals_state.dart';

class RentalsCubit extends Cubit<RentalsState> {
  final RentalsRepository rentalsRepository;
  final int userId;

  RentalsCubit({
    required this.rentalsRepository,
    required this.userId,
  }) : super(const RentalsState());

  /// Load all rentals for the current user
  Future<void> loadRentals() async {
    emit(state.copyWith(isLoading: true, error: null));
    
    try {
      final rentals = await rentalsRepository.getRentals(userId);
      emit(state.copyWith(
        rentals: rentals,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to load rentals: $e',
      ));
    }
  }

  /// Add a new rental
  Future<void> addRental({
    required int carId,
    required DateTime startDate,
    required DateTime endDate,
    required double price,
    String? pickupLocation,
    String? dropoffLocation,
  }) async {
    try {
      await rentalsRepository.addRental(
        userId: userId,
        carId: carId,
        startDate: startDate,
        endDate: endDate,
        price: price,
        status: 'active',
        pickupLocation: pickupLocation,
        dropoffLocation: dropoffLocation,
      );
      
      // Reload rentals to update UI
      await loadRentals();
    } catch (e) {
      emit(state.copyWith(
        error: 'Failed to create rental: $e',
      ));
    }
  }

  /// Delete a rental
  Future<void> deleteRental(int rentalId) async {
    try {
      await rentalsRepository.deleteRental(rentalId);
      
      // Reload rentals to update UI
      await loadRentals();
    } catch (e) {
      emit(state.copyWith(
        error: 'Failed to delete rental: $e',
      ));
    }
  }

  /// Update rental status
  Future<void> updateRentalStatus(int rentalId, RentalStatus status) async {
    try {
      final statusString = Rental.statusToString(status);
      await rentalsRepository.updateRentalStatus(rentalId, statusString);
      
      // Reload rentals to update UI
      await loadRentals();
    } catch (e) {
      emit(state.copyWith(
        error: 'Failed to update rental status: $e',
      ));
    }
  }

  /// Complete a rental (change status to completed)
  Future<void> completeRental(int rentalId) async {
    await updateRentalStatus(rentalId, RentalStatus.completed);
  }

  /// Cancel a rental (change status to cancelled)
  Future<void> cancelRental(int rentalId) async {
    await updateRentalStatus(rentalId, RentalStatus.cancelled);
  }

  /// Get rentals count
  int get rentalsCount => state.rentals.length;

  /// Get active rentals count
  int get activeRentalsCount => state.activeRentals.length;
}
