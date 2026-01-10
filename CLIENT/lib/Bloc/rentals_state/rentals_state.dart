import '../../domain/entities/rental.dart';

class RentalsState {
  final List<Rental> rentals;
  final bool isLoading;
  final String? error;

  const RentalsState({
    this.rentals = const [],
    this.isLoading = false,
    this.error,
  });

  RentalsState copyWith({
    List<Rental>? rentals,
    bool? isLoading,
    String? error,
  }) {
    return RentalsState(
      rentals: rentals ?? this.rentals,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Get active rentals (pending_approval, reserved, rented)
  List<Rental> get activeRentals => rentals
      .where((r) =>
          r.status == RentalStatus.pendingApproval ||
          r.status == RentalStatus.reserved ||
          r.status == RentalStatus.rented)
      .toList();

  /// Get completed rentals
  List<Rental> get completedRentals =>
      rentals.where((r) => r.status == RentalStatus.completed).toList();

  /// Get cancelled rentals
  List<Rental> get cancelledRentals =>
      rentals.where((r) => r.status == RentalStatus.cancelled).toList();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RentalsState &&
        other.rentals == rentals &&
        other.isLoading == isLoading &&
        other.error == error;
  }

  @override
  int get hashCode => rentals.hashCode ^ isLoading.hashCode ^ error.hashCode;
}
