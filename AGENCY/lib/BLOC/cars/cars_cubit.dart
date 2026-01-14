import 'package:flutter_bloc/flutter_bloc.dart';
import 'cars_state.dart';
import '../../data/repos/cars/cars_repository.dart';
import '../../data/repos/cars/cars_repository_impl.dart';

/// Cars Cubit
/// Manages the state of car management operations
/// Handles fetching, creating, updating, and deleting cars
class CarsCubit extends Cubit<CarsState> {
  final CarsRepository _carsRepository;

  CarsCubit({CarsRepository? carsRepository})
    : _carsRepository = carsRepository ?? CarsRepositoryImpl(),
      super(const CarsInitial());

  /// Fetch all cars for the logged-in agency
  Future<void> fetchCars() async {
    try {
      emit(const CarsLoading());
      print('🔄 CUBIT: Fetching cars...');

      final cars = await _carsRepository.getCars();

      print('✅ CUBIT: Fetched ${cars.length} cars');
      emit(CarsLoaded(cars));
    } catch (e) {
      print('❌ CUBIT ERROR: $e');
      String errorMessage = 'Failed to load cars';

      if (e.toString().contains('Not authenticated')) {
        errorMessage = 'Please login again';
      } else if (e.toString().contains('SocketException')) {
        errorMessage =
            'Cannot connect to server. Please check your connection.';
      }

      emit(CarsError(errorMessage));
    }
  }

  /// Create a new car
  Future<void> createCar(
    Map<String, dynamic> carData, [
    List<dynamic>? images,
  ]) async {
    try {
      emit(const CarCreating());
      print('🔄 CUBIT: Creating car...');

      final car = await _carsRepository.createCar(carData);

      if (images != null && images.isNotEmpty) {
        print('📸 CUBIT: Uploading ${images.length} images...');
        await _carsRepository.uploadCarImages(car['id'], images);
      }

      print('✅ CUBIT: Car created successfully');
      emit(CarCreated(car));

      // Refresh the car list after creation
      await fetchCars();
    } catch (e) {
      print('❌ CUBIT ERROR: $e');
      emit(CarsError('Failed to create car: ${e.toString()}'));
    }
  }

  /// Update an existing car
  Future<void> updateCar(
    String carId,
    Map<String, dynamic> carData, [
    List<dynamic>? images,
  ]) async {
    try {
      emit(const CarUpdating());
      print('🔄 CUBIT: Updating car...');

      final car = await _carsRepository.updateCar(carId, carData);

      if (images != null && images.isNotEmpty) {
        print('📸 CUBIT: Uploading ${images.length} updated images...');
        await _carsRepository.uploadCarImages(carId, images);
      }

      print('✅ CUBIT: Car updated successfully');
      emit(CarUpdated(car));

      // Refresh the car list after update
      await fetchCars();
    } catch (e) {
      print('❌ CUBIT ERROR: $e');
      emit(CarsError('Failed to update car: ${e.toString()}'));
    }
  }

  /// Quick update car status only
  Future<void> updateCarStatus(String carId, String status) async {
    try {
      print('🔄 CUBIT: Updating car status to $status...');

      await _carsRepository.updateCar(carId, {'availabilityStatus': status});

      print('✅ CUBIT: Car status updated successfully');

      // Refresh the car list after update
      await fetchCars();
    } catch (e) {
      print('❌ CUBIT ERROR: $e');
      emit(CarsError('Failed to update car status: ${e.toString()}'));
    }
  }

  /// Delete a car
  Future<void> deleteCar(String carId) async {
    try {
      emit(const CarDeleting());
      print('🔄 CUBIT: Deleting car...');

      await _carsRepository.deleteCar(carId);

      print('✅ CUBIT: Car deleted successfully');
      emit(const CarDeleted());

      // Refresh the car list after deletion
      await fetchCars();
    } catch (e) {
      print('❌ CUBIT ERROR: $e');
      emit(CarsError('Failed to delete car: ${e.toString()}'));
    }
  }

  /// Refresh the car list
  Future<void> refresh() async {
    await fetchCars();
  }
}
