import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../home_state/home_data_state.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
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

  void updateFuelType(String? fuelType) {
    emit(state.copyWith(selectedFuelType: fuelType));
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
      selectedFuelType: null,
      seatsRange: const RangeValues(2, 9),
      priceRange: const RangeValues(0, 1000),
      selectedCategory: null,
      showFilters: state.showFilters,
    ));
  }

  List<Map<String, dynamic>> getFilteredCars(HomeDataState homeState) {
    List<Map<String, dynamic>> cars = List.from(homeState.cars);

    // Search query filter
    final query = state.searchQuery.toLowerCase().trim();
    if (query.isNotEmpty) {
      cars = cars.where((car) {
        final make = (car['car_make'] as String? ?? '').toLowerCase();
        final model = (car['car_model'] as String? ?? '').toLowerCase();
        final title = '$make $model'.toLowerCase();
        return title.contains(query);
      }).toList();
    }

    // Brand filter
    if (state.selectedBrand != null) {
      cars = cars.where((car) {
        return (car['car_make'] as String?)?.toLowerCase() ==
            state.selectedBrand!.toLowerCase();
      }).toList();
    }

    // Model filter
    if (state.selectedModel != null) {
      cars = cars.where((car) {
        return (car['car_model'] as String?)?.toLowerCase() ==
            state.selectedModel!.toLowerCase();
      }).toList();
    }

    // Year range filter
    cars = cars.where((car) {
      final year = car['car_year'] as int? ?? 0;
      return year >= state.yearRange.start && year <= state.yearRange.end;
    }).toList();

    // Fuel type filter
    if (state.selectedFuelType != null) {
      cars = cars.where((car) {
        final powerType = (car['power_type'] as String? ?? '').toLowerCase();
        final fuelMap = {
          'Petrol': 'gasoline',
          'Diesel': 'diesel',
          'Electric': 'electric',
          'Hybrid': 'hybrid',
        };
        return powerType == fuelMap[state.selectedFuelType]?.toLowerCase();
      }).toList();
    }

    // Seats range filter
    cars = cars.where((car) {
      final seats = car['seating_capacity'] as int? ?? 0;
      return seats >= state.seatsRange.start && seats <= state.seatsRange.end;
    }).toList();

    // Price range filter
    cars = cars.where((car) {
      final pricing = car['pricing'] as List<dynamic>? ?? [];
      if (pricing.isEmpty) return false;
      final minPrice = pricing
          .map((p) => (p['price'] as num).toDouble())
          .reduce((a, b) => a < b ? a : b);
      return minPrice >= state.priceRange.start &&
          minPrice <= state.priceRange.end;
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
          final carCategory =
              (car['category_type'] as String? ?? '').toLowerCase();
          return carCategory == categoryKey.toLowerCase();
        }).toList();
      }
    }

    return cars;
  }
}

