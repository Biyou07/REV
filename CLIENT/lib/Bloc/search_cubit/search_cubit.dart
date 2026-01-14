import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../home_state/home_data_state.dart';
import '../../data/models/car_model.dart';
import '../../data/repos/cars/cars_repository_impl.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final _carsRepository = CarsRepositoryImpl();

  SearchCubit() : super(SearchState.initial());

  void updateSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void updateBrand(String? brand) {
    emit(state.copyWith(selectedBrand: brand));
  }

  void updateModel(String? model) {
    emit(state.copyWith(selectedModel: model));
  }

  void updateYearRange(RangeValues range) {
    emit(state.copyWith(yearRange: range));
  }

  void updateTransmission(String? transmission) {
    emit(state.copyWith(selectedTransmission: transmission));
  }

  void updateFuelType(String? fuelType) {
    emit(state.copyWith(selectedFuelType: fuelType));
  }

  void updateBodyType(String? bodyType) {
    emit(state.copyWith(selectedBodyType: bodyType));
  }

  void updateSeatsRange(RangeValues range) {
    emit(state.copyWith(seatsRange: range));
  }

  void updatePriceRange(RangeValues range) {
    emit(state.copyWith(priceRange: range));
  }

  void updateCategory(String? category) {
    emit(state.copyWith(selectedCategory: category));
  }

  void updateAgency(String? agency) {
    print('🏢 SearchCubit.updateAgency() called with: "$agency"');
    emit(state.copyWith(selectedAgency: agency));
    print(
        '🏢 SearchCubit state after update: selectedAgency = "${state.selectedAgency}"');
  }

  void toggleFilters() {
    emit(state.copyWith(showFilters: !state.showFilters));
  }

  void clearFilters() {
    final currentYear = DateTime.now().year;
    emit(SearchState(
      searchQuery: '',
      selectedBrand: null,
      selectedModel: null,
      yearRange: RangeValues(1990, currentYear.toDouble()),
      selectedTransmission: null,
      selectedFuelType: null,
      selectedBodyType: null,
      seatsRange: const RangeValues(2, 9),
      priceRange: const RangeValues(0, 1000),
      selectedCategory: null,
      selectedAgency: null,
      showFilters: state.showFilters,
    ));
  }

  /// Search cars using backend API with filters
  Future<List<CarPreview>> searchCarsWithFilters() async {
    try {
      return await _carsRepository.searchCars(
        query: state.searchQuery.isEmpty ? null : state.searchQuery,
        category: state.selectedCategory,
        transmission: state.selectedTransmission,
        fuelType: state.selectedFuelType,
        bodyType: state.selectedBodyType,
        minYear: state.yearRange.start.toInt(),
        maxYear: state.yearRange.end.toInt(),
        minSeats: state.seatsRange.start.toInt(),
        maxSeats: state.seatsRange.end.toInt(),
        agency: state.selectedAgency,
      );
    } catch (e) {
      print('Error searching cars: $e');
      return [];
    }
  }

  List<CarPreview> getFilteredCars(HomeDataState homeState) {
    // Collect all cars from all categories
    List<CarPreview> cars = [];
    for (final category in homeState.carsByCategory.keys) {
      final categoryCars = homeState.getCars(category);
      cars.addAll(categoryCars);
    }

    // Search query filter
    final query = state.searchQuery.toLowerCase().trim();
    if (query.isNotEmpty) {
      cars = cars.where((car) {
        final make = car.brand.toLowerCase();
        final model = car.model.toLowerCase();
        final title = '$make $model'.toLowerCase();
        return title.contains(query);
      }).toList();
    }

    // Brand filter
    if (state.selectedBrand != null) {
      cars = cars.where((car) {
        return car.brand.toLowerCase() == state.selectedBrand!.toLowerCase();
      }).toList();
    }

    // Model filter
    if (state.selectedModel != null) {
      cars = cars.where((car) {
        return car.model.toLowerCase() == state.selectedModel!.toLowerCase();
      }).toList();
    }

    // Year range filter
    cars = cars.where((car) {
      return car.year >= state.yearRange.start.toInt() &&
          car.year <= state.yearRange.end.toInt();
    }).toList();

    // Fuel type filter - Note: CarPreview doesn't have fuel_type, skipping for now
    // This would need to be added to CarPreview if needed

    // Seats range filter - Note: CarPreview doesn't have seats, skipping for now
    // This would need to be added to CarPreview if needed

    // Price range filter
    cars = cars.where((car) {
      return car.price >= state.priceRange.start &&
          car.price <= state.priceRange.end;
    }).toList();

    // Category filter
    if (state.selectedCategory != null) {
      final categoryMap = {
        'Economy': 'vacation',
        'Luxury': 'marriages/events',
        'Sports': 'family',
        'Family': 'family',
        'Business': 'marriages/events',
      };
      final categoryKey = categoryMap[state.selectedCategory] ?? '';
      if (categoryKey.isNotEmpty) {
        cars = cars.where((car) {
          return car.category.toLowerCase() == categoryKey.toLowerCase();
        }).toList();
      }
    }

    // Agency filter
    if (state.selectedAgency != null) {
      cars = cars.where((car) {
        return car.agencyName.toLowerCase() ==
            state.selectedAgency!.toLowerCase();
      }).toList();
    }

    return cars;
  }
}
