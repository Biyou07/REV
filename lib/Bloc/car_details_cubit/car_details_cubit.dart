import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/rental.dart';
import '../rental_state/rental_cubit.dart';
import 'car_details_state.dart';

class CarDetailsCubit extends Cubit<CarDetailsState> {
  final RentalCubit rentalCubit;

  CarDetailsCubit({
    required Rental rental,
    required this.rentalCubit,
  }) : super(CarDetailsState(
          rental: rental,
          currentImageIndex: 0,
          isFavorite: rentalCubit.isFavorite(rental.id),
        ));

  // Business logic methods
  void toggleFavorite() {
    rentalCubit.toggleFavorite(state.rental.id, rental: state.rental);
    emit(state.copyWith(
      isFavorite: rentalCubit.isFavorite(state.rental.id),
    ));
  }

  void changeImage(int index) {
    emit(state.copyWith(currentImageIndex: index));
  }

  double calculateDailyRate() {
    final baseRatePerDay = state.rental.price / 1.12;
    final defaultDays =
        state.rental.endDate.difference(state.rental.startDate).inDays;
    return defaultDays > 0
        ? baseRatePerDay / defaultDays
        : state.rental.price / 3;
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
    return '${state.rental.price.toStringAsFixed(2)} DA';
  }
}

