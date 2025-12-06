import 'package:flutter_bloc/flutter_bloc.dart';
import 'home_data_state.dart';
import '../../data/repos/car_repository.dart';

class HomeDataCubit extends Cubit<HomeDataState> {
  final CarRepository carRepository;

  HomeDataCubit({required this.carRepository}) : super(HomeDataState.initial());

  /// Load cars for a specific category
  /// [category] required category name
  Future<void> loadCars({
    required String category,
  }) async {
    emit(state.copyWithCategory(
      category,
      isLoading: true,
      hasError: false,
    ));

    try {
      final cars = await carRepository.getCarsForHome(
        category: category,
      );

      emit(state.copyWithCategory(
        category,
        cars: cars,
        isLoading: false,
        hasError: false,
      ));
    } catch (error) {
      emit(state.copyWithCategory(
        category,
        isLoading: false,
        hasError: true,
      ));
    }
  }

  /// Load initial cars for all categories (when selectedCategory is 'all')
  Future<void> loadAllCategories() async {
    final categories = CarRepository.homeCategories;
    for (final category in categories) {
      await loadCars(category: category);
    }
  }

  /// Select a category and load cars for that category only
  void selectCategory(String category) {
    emit(state.copyWith(selectedCategory: category));
    if (category == 'all') {
      loadAllCategories();
    } else {
      loadCars(category: category);
    }
  }

  /// Reset category to "all" and load all categories
  void resetCategory() {
    emit(state.copyWith(selectedCategory: 'all'));
    loadAllCategories();
  }

  /// Get sections to show on home screen depending on selectedCategory
  List<Map<String, String>> getSectionsToShow() {
    final selectedCategory = state.selectedCategory;

    if (selectedCategory == 'all') {
      return [
        {'title': 'Event', 'key': 'event'},
        {'title': 'Family', 'key': 'family'},
        {'title': 'Vacation', 'key': 'vacation'},
        {'title': 'Business', 'key': 'business'},
        {'title': 'Airport Transfer', 'key': 'airport transfer'},
        {'title': 'Adventure / Off-road', 'key': 'adventure / off-road'},
        {'title': 'Luxury / VIP', 'key': 'luxury / vip'},
        {'title': 'Daily Commute', 'key': 'daily commute'},
      ];
    }

    final categoryTitleMap = {
      'event': 'Event',
      'family': 'Family',
      'vacation': 'Vacation',
      'business': 'Business',
      'airport transfer': 'Airport Transfer',
      'adventure / off-road': 'Adventure / Off-road',
      'luxury / vip': 'Luxury / VIP',
      'daily commute': 'Daily Commute',
    };

    final String title = categoryTitleMap[selectedCategory] ??
        selectedCategory[0].toUpperCase() + selectedCategory.substring(1);

    return [
      {'title': title, 'key': selectedCategory}
    ];
  }
}
