import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'home_data_state.dart';

class HomeDataCubit extends Cubit<HomeDataState> {
  HomeDataCubit() : super(HomeDataState.initial());

  Future<void> loadCars() async {
    emit(state.copyWith({
      'isLoading': true,
      'hasError': false,
    }));

    try {
      await Future.delayed(
          const Duration(milliseconds: 500)); // Simulate network delay

      final String raw = await rootBundle
          .loadString('lib/data/datasources/local/data_sample.json');
      final List<dynamic> list = json.decode(raw) as List<dynamic>;

      emit(state.copyWith({
        'cars': list.cast<Map<String, dynamic>>(),
        'isLoading': false,
        'hasError': false,
      }));
    } catch (error) {
      emit(state.copyWith({
        'cars': [],
        'isLoading': false,
        'hasError': true,
      }));
    }
  }

  void selectCategory(String category) {
    emit(state.copyWith({'selectedCategory': category}));
  }

  void resetCategory() {
    emit(state.copyWith({'selectedCategory': 'all'}));
  }

  String formatRandomPrice(List<dynamic> pricing) {
    if (pricing.isEmpty) return 'Price not available';

    final random = Random();
    final choice =
        pricing[random.nextInt(pricing.length)] as Map<String, dynamic>;
    final int days = choice['days'] as int;
    final num price = choice['price'] as num;

    return '${price.toStringAsFixed(0)}.000 DA for ${days} ${days == 1 ? 'day' : 'days'}';
  }

  // Pure business logic - creates Rental entity without navigation
  Map<String, dynamic> createRentalDataFromCar(Map<String, dynamic> car) {
    final random = Random();
    final pricingList = car['pricing'] as List<dynamic>;
    final selectedPricing = pricingList.isNotEmpty
        ? pricingList[random.nextInt(pricingList.length)]
            as Map<String, dynamic>
        : {'price': 0, 'days': 3};

    return {
      'id': '${car['car_make']}-${car['car_model']}-${car['car_year']}',
      'title': '${car['car_make']} ${car['car_model']} ${car['car_year']}',
      'price': (selectedPricing['price'] as num).toDouble() * 1000.0,
      'imageAsset': car['image_url'] as String,
      'provider': car['agency_name'] as String? ?? 'Provider',
      'rating': (car['reviews'] as num).toDouble(),
    };
  }

  // Pure data transformation - returns data structure without UI concerns
  List<Map<String, String>> getSectionsToShow() {
    final selectedCategory = state.selectedCategory;

    if (selectedCategory == 'all') {
      return [
        {'title': 'Marriages / Events', 'key': 'marriages/events'},
        {'title': 'Family', 'key': 'family'},
        {'title': 'Vacation', 'key': 'vacation'},
      ];
    }

    final String key =
        selectedCategory == 'events' ? 'marriages/events' : selectedCategory;
    final String title = selectedCategory == 'events'
        ? 'Marriages / Events'
        : selectedCategory[0].toUpperCase() + selectedCategory.substring(1);

    return [
      {'title': title, 'key': key}
    ];
  }

  // Pure data filtering - no UI logic
  List<Map<String, dynamic>> filterCarsByCategoryKey(String categoryKey) {
    return state.cars.where((car) {
      final carCategory = (car['category_type'] as String).toLowerCase();
      return carCategory == categoryKey.toLowerCase();
    }).toList();
  }
}
