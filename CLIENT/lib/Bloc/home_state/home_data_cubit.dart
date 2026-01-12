import 'package:flutter_bloc/flutter_bloc.dart';
import 'home_data_state.dart';
import '../../data/repos/api/cars_repository_api.dart';
import '../../data/models/car_model.dart';

class HomeDataCubit extends Cubit<HomeDataState> {
  final CarsRepositoryApi carsRepository;

  HomeDataCubit({required this.carsRepository})
      : super(HomeDataState.initial());

  /// Load cars for a specific category
  /// [category] required category name
  Future<void> loadCars({
    required String category,
  }) async {
    print('\n🎯 CUBIT: HomeDataCubit.loadCars() called');
    print('📂 Category: $category');

    emit(state.copyWithCategory(
      category,
      isLoading: true,
      hasError: false,
    ));

    try {
      print('📞 Calling carsRepository.getCars(category: $category)...');
      final cars = await carsRepository.getCars(
        category: category,
      );
      print('✅ CUBIT: Received ${cars.length} cars from repository');

      emit(state.copyWithCategory(
        category,
        cars: cars,
        isLoading: false,
        hasError: false,
      ));
    } catch (error) {
      print('❌ CUBIT ERROR: Failed to load cars - $error');
      print('Stack trace: ${StackTrace.current}');

      emit(state.copyWithCategory(
        category,
        isLoading: false,
        hasError: true,
      ));
    }
  }

  /// Load initial cars for all categories (when selectedCategory is 'all')
  Future<void> loadAllCategories() async {
    print('\n🎯 CUBIT: HomeDataCubit.loadAllCategories() called');
    final categories = CarsRepositoryApi.homeCategories;

    // Load all categories and agencies in parallel
    print(
        '⚡ Loading ${categories.length} categories and agencies in parallel...');

    final results = await Future.wait([
      ...categories.map((category) => loadCars(category: category)),
      loadAgencies(),
    ]);

    print('✅ All categories and agencies loaded');
  }

  /// Load all registered agencies from the backend
  Future<void> loadAgencies() async {
    print('\n🏢 CUBIT: Loading agencies...');
    try {
      final agencies = await carsRepository.getAgencies();
      print('✅ CUBIT: Received ${agencies.length} agencies');

      emit(state.copyWith(availableAgencies: agencies.toSet()));
    } catch (error) {
      print('❌ CUBIT ERROR: Failed to load agencies - $error');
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

  /// Select an agency to filter cars
  /// [agency] the agency name or null for all agencies
  void selectAgency(String? agency) {
    emit(state.copyWith(selectedAgency: agency));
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
