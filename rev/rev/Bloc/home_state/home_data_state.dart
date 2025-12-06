import '../../data/models/car_model.dart';

class HomeDataState {
  final String selectedCategory;
  final Map<String, List<CarPreview>> carsByCategory;
  final Map<String, bool> isLoadingByCategory;
  final Map<String, bool> hasErrorByCategory;

  const HomeDataState({
    required this.selectedCategory,
    required this.carsByCategory,
    required this.isLoadingByCategory,
    required this.hasErrorByCategory,
  });

  /// Whether the global UI is loading (any category is loading)
  bool get isLoading => isLoadingByCategory.values.any((loading) => loading);

  /// Whether any category has an error
  bool get hasError => hasErrorByCategory.values.any((error) => error);

  /// Get cars for a specific category
  List<CarPreview> getCars(String category) => carsByCategory[category] ?? [];

  /// Copy with updates for global fields
  HomeDataState copyWith({
    String? selectedCategory,
    Map<String, List<CarPreview>>? carsByCategory,
    Map<String, bool>? isLoadingByCategory,
    Map<String, bool>? hasErrorByCategory,
  }) {
    return HomeDataState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      carsByCategory: carsByCategory ?? this.carsByCategory,
      isLoadingByCategory: isLoadingByCategory ?? this.isLoadingByCategory,
      hasErrorByCategory: hasErrorByCategory ?? this.hasErrorByCategory,
    );
  }

  /// Copy with updates for a single category (used in Cubit)
  HomeDataState copyWithCategory(String category, {
    List<CarPreview>? cars,
    bool? isLoading,
    bool? hasError,
  }) {
    final updatedCarsByCategory = Map<String, List<CarPreview>>.from(carsByCategory);
    if (cars != null) updatedCarsByCategory[category] = cars;

    final updatedIsLoading = Map<String, bool>.from(isLoadingByCategory);
    if (isLoading != null) updatedIsLoading[category] = isLoading;

    final updatedHasError = Map<String, bool>.from(hasErrorByCategory);
    if (hasError != null) updatedHasError[category] = hasError;

    return HomeDataState(
      selectedCategory: this.selectedCategory,
      carsByCategory: updatedCarsByCategory,
      isLoadingByCategory: updatedIsLoading,
      hasErrorByCategory: updatedHasError,
    );
  }

  /// Initial state factory
  factory HomeDataState.initial() {
    final categories = [
      'event',
      'family',
      'vacation',
      'business',
      'airport transfer',
      'adventure / off-road',
      'luxury / vip',
      'daily commute',
    ];

    return HomeDataState(
      selectedCategory: 'all',
      carsByCategory: {for (var cat in categories) cat: []},
      isLoadingByCategory: {for (var cat in categories) cat: false},
      hasErrorByCategory: {for (var cat in categories) cat: false},
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeDataState &&
        other.selectedCategory == selectedCategory &&
        other.carsByCategory.toString() == carsByCategory.toString() &&
        other.isLoadingByCategory.toString() == isLoadingByCategory.toString() &&
        other.hasErrorByCategory.toString() == hasErrorByCategory.toString();
  }

  @override
  int get hashCode => Object.hash(
        selectedCategory,
        carsByCategory.toString(),
        isLoadingByCategory.toString(),
        hasErrorByCategory.toString(),
      );
}
