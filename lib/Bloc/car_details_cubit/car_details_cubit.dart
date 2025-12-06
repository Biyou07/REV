import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/car_repository.dart';
import '../../data/models/car_model.dart';
import '../rental_state/rental_cubit.dart';
import 'car_details_state.dart';
import '../../../data/models/car_model.dart';

class CarDetailsCubit extends Cubit<CarDetailsState> {
  final CarRepository carRepository;
  final RentalCubit rentalCubit;

  CarDetailsCubit({
    required this.carRepository,
    required this.rentalCubit,
  }) : super(const CarDetailsState());

  /// Load car details from database by ID
  Future<void> loadCarDetails(int carId) async {
    emit(state.copyWith(isLoading: true, error: null));
    
    try {
      final carDetails = await carRepository.getCarDetailsById(carId);
      
      if (carDetails == null) {
        emit(state.copyWith(
          isLoading: false,
          error: 'Car not found',
        ));
        return;
      }

      emit(state.copyWith(
        carDetails: carDetails,
        isLoading: false,
        isFavorite: rentalCubit.isFavorite(carId),
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to load car details: $e',
      ));
    }
  }

  /// Toggle favorite status for this car
  void toggleFavorite() {
    if (state.carDetails == null) return;
    
    final carId = state.carDetails!.id;
    rentalCubit.toggleFavorite(carId);
    
    emit(state.copyWith(
      isFavorite: rentalCubit.isFavorite(carId),
    ));
  }

  /// Change the currently displayed image index
  void changeImage(int index) {
    if (index >= 0 && index < state.images.length) {
      emit(state.copyWith(currentImageIndex: index));
    }
  }

  /// Get car specifications as a map
  Map<String, String> getCarSpecs() {
    final car = state.carDetails;
    if (car == null) return {};
    
    return {
      'Transmission': car.transmission ?? 'N/A',
      'Fuel Type': car.fuelType ?? 'N/A',
      'Seats': car.seats != null ? '${car.seats} seats' : 'N/A',
      'Doors': car.doors != null ? '${car.doors} doors' : 'N/A',
      'Color': car.color ?? 'N/A',
    };
  }

  /// Calculate daily rate from total price and number of days
  double calculateDailyRate() {
    final car = state.carDetails;
    if (car == null || car.numOfDays == 0) return 0.0;
    return car.price / car.numOfDays;
  }

  /// Get formatted price string
  String getFormattedPrice() {
    final car = state.carDetails;
    if (car == null) return '0.00 DA';
    return '${car.price.toStringAsFixed(2)} DA';
  }
}
