import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/api/cars_repository_api.dart';
import '../../data/models/car_model.dart';
import '../favorites_state/favorites_cubit.dart';
import 'car_details_state.dart';

class CarDetailsCubit extends Cubit<CarDetailsState> {
  final CarsRepositoryApi carsRepository;
  final FavoritesCubit favoritesCubit;

  CarDetailsCubit({
    required this.carsRepository,
    required this.favoritesCubit,
  }) : super(const CarDetailsState());

  /// Load car details from API by ID
  Future<void> loadCarDetails(String carId) async {
    print('\n🎯 CarDetailsCubit: Loading car details for ID: $carId');
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final carDetails = await carsRepository.getCarById(carId);

      if (carDetails == null) {
        print('❌ CarDetailsCubit: Car not found');
        emit(state.copyWith(
          isLoading: false,
          error: 'Car not found',
        ));
        return;
      }

      print(
          '✅ CarDetailsCubit: Car details loaded - ${carDetails.brand} ${carDetails.model}');
      emit(state.copyWith(
        carDetails: carDetails,
        isLoading: false,
        isFavorite: favoritesCubit.isFavorite(carId),
      ));
    } catch (e) {
      print('❌ CarDetailsCubit: Error loading car details - $e');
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
    favoritesCubit.toggleFavorite(carId);

    emit(state.copyWith(
      isFavorite: favoritesCubit.isFavorite(carId),
    ));
  }

  /// Change the currently displayed image index
  void changeImage(int index) {
    emit(state.copyWith(currentImageIndex: index));
  }

  /// Get car specifications as a map
  Map<String, String> getCarSpecs() {
    final car = state.carDetails;
    if (car == null) return {};

    return {
      'Transmission': car.transmission ?? 'N/A',
      'Fuel Type': car.fuelType ?? 'N/A',
      'Seats': car.seats != null ? '${car.seats}' : 'N/A',
      'Doors': car.doors != null ? '${car.doors}' : 'N/A',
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
