import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repos/car_repository.dart';
import '../../../data/repos/car_image_repository.dart';
import '../../../data/repos/agency_repository.dart';
import '../rental_state/rental_cubit.dart';
import 'car_details_state.dart';
import '../../../data/models/car_model.dart';

class CarDetailsCubit extends Cubit<CarDetailsState> {
  final CarRepository _carRepository;
  final CarImageRepository _carImageRepository;
  final AgencyRepository _agencyRepository;
  final RentalCubit rentalCubit;

  CarDetailsCubit({
    required int carId,
    required this.rentalCubit,
    CarRepository? carRepository,
    CarImageRepository? carImageRepository,
    AgencyRepository? agencyRepository,
  })  : _carRepository = carRepository ?? CarRepository(),
        _carImageRepository = carImageRepository ?? CarImageRepository(),
        _agencyRepository = agencyRepository ?? AgencyRepository(),
        super(CarDetailsState(isLoading: true)) {
    _loadCarDetails(carId);
  }

  Future<void> _loadCarDetails(int carId) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final car = await _carRepository.getCarDetailsById(carId);
      if (car == null) {
        emit(state.copyWith(
          isLoading: false,
          error: 'Car not found',
        ));
        return;
      }

      final images = await _carImageRepository.getCarImagesByCarId(carId);
      final agency = await _agencyRepository.getAgencyById(car.agencyId);

      final carWithAgency = CarDetails(
        id: car.id,
        agencyId: car.agencyId,
        brand: car.brand,
        model: car.model,
        year: car.year,
        category: car.category,
        type: car.type,
        transmission: car.transmission,
        fuelType: car.fuelType,
        seats: car.seats,
        doors: car.doors,
        color: car.color,
        description: car.description,
        avgRating: car.avgRating,
        numReviews: car.numReviews,
        price: car.price,
        numOfDays: car.numOfDays,
        agencyName: agency?.name ?? car.agencyName,
      );

      emit(state.copyWith(
        car: carWithAgency,
        images: images,
        isLoading: false,
        isFavorite: rentalCubit.isFavorite(carId.toString()),
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
  }

  void toggleFavorite() {
    if (state.car == null) return;
    rentalCubit.toggleFavorite(state.car!.id.toString());
    emit(state.copyWith(
      isFavorite: rentalCubit.isFavorite(state.car!.id.toString()),
    ));
  }

  void changeImage(int index) {
    if (index >= 0 && index < state.images.length) {
      emit(state.copyWith(currentImageIndex: index));
    }
  }

  double calculateDailyRate() {
    if (state.car == null) return 0.0;
    final baseRatePerDay = state.car!.price / 1.12;
    return state.car!.numOfDays > 0
        ? baseRatePerDay / state.car!.numOfDays
        : baseRatePerDay;
  }

  Map<String, String> getCarSpecs() {
    if (state.car == null) {
      return {
        'transmission': '-',
        'seats': '-',
        'fuelType': '-',
        'doors': '-',
      };
    }

    final car = state.car!;
    return {
      'transmission': car.transmission ?? 'N/A',
      'seats': car.seats != null ? '${car.seats} seats' : 'N/A',
      'fuelType': car.fuelType ?? 'N/A',
      'doors': car.doors != null ? '${car.doors} doors' : 'N/A',
      'color': car.color ?? 'N/A',
      'type': car.type ?? 'N/A',
    };
  }

  String getDescription() {
    return state.car?.description ??
        'No description available for this vehicle.';
  }

  String getFormattedPrice() {
    if (state.car == null) return '0.00 DA';
    return '${state.car!.price.toStringAsFixed(2)} DA';
  }
}

