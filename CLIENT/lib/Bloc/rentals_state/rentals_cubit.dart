import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/api/rentals_repository_api.dart';
import '../../domain/entities/rental.dart';
import 'rentals_state.dart';

class RentalsCubit extends Cubit<RentalsState> {
  final RentalsRepositoryApi rentalsRepository;
  final int userId;

  RentalsCubit({
    required this.rentalsRepository,
    required this.userId,
  }) : super(const RentalsState());

  /// Load all rentals for the current user
  Future<void> loadRentals() async {
    print('\n🎯 CUBIT: RentalsCubit.loadRentals() called');
    print('👤 Current userId: $userId');

    emit(state.copyWith(isLoading: true, error: null));

    try {
      print('📞 Calling rentalsRepository.getRentals($userId)...');
      final rentals = await rentalsRepository.getRentals(userId);
      print('✅ CUBIT: Received ${rentals.length} rentals from repository');

      emit(state.copyWith(
        rentals: rentals,
        isLoading: false,
      ));
    } catch (e) {
      print('❌ CUBIT ERROR: Failed to load rentals - $e');
      print('Stack trace: ${StackTrace.current}');

      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to load rentals: $e',
      ));
    }
  }

  /// Add a new rental
  Future<void> addRental({
    required String carId,
    required DateTime startDate,
    required DateTime endDate,
    required double price,
    String? pickupLocation,
    String? dropoffLocation,
  }) async {
    print('\n🎯 CUBIT: RentalsCubit.addRental() called');
    print('🚗 Car ID: $carId, Price: \$$price');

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
  Future<void> deleteRental(String rentalId) async {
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
  Future<void> updateRentalStatus(String rentalId, RentalStatus status) async {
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
  Future<void> completeRental(String rentalId) async {
    await updateRentalStatus(rentalId, RentalStatus.completed);
  }

  /// Cancel a rental (change status to cancelled)
  Future<void> cancelRental(String rentalId) async {
    await updateRentalStatus(rentalId, RentalStatus.cancelled);
  }

  /// Get rentals count
  int get rentalsCount => state.rentals.length;

  /// Get active rentals count
  int get activeRentalsCount => state.activeRentals.length;
}
