import '../../data/models/car_model.dart';

class HomeDataState {
  final String selectedCategory;
  final String? selectedAgency; // null means "all agencies"
  final Map<String, List<CarPreview>> carsByCategory;
  final Map<String, bool> isLoadingByCategory;
  final Map<String, bool> hasErrorByCategory;
  final Set<String> availableAgencies; // List of unique agency names

  const HomeDataState({
    required this.selectedCategory,
    this.selectedAgency,
    required this.carsByCategory,
    required this.isLoadingByCategory,
    required this.hasErrorByCategory,
    required this.availableAgencies,
  });

  /// Whether the global UI is loading (any category is loading)
  bool get isLoading => isLoadingByCategory.values.any((loading) => loading);

  /// Whether any category has an error
  bool get hasError => hasErrorByCategory.values.any((error) => error);

  /// Get cars for a specific category
  List<CarPreview> getCars(String category) => carsByCategory[category] ?? [];

  /// Get cars filtered by selected agency
  List<CarPreview> getFilteredCars(String category) {
    List<CarPreview> cars = getCars(category);
    if (selectedAgency != null && selectedAgency != 'all') {
      // Filter cars by agency - need to check against car's agencyId or agencyName
      // For now, we'll need to update CarPreview model to include agencyName
    }
    return cars;
  }

  /// Copy with updates for global fields
  HomeDataState copyWith({
    String? selectedCategory,
    String? selectedAgency,
    Map<String, List<CarPreview>>? carsByCategory,
    Map<String, bool>? isLoadingByCategory,
    Map<String, bool>? hasErrorByCategory,
    Set<String>? availableAgencies,
  }) {
    return HomeDataState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedAgency: selectedAgency ?? this.selectedAgency,
      carsByCategory: carsByCategory ?? this.carsByCategory,
      isLoadingByCategory: isLoadingByCategory ?? this.isLoadingByCategory,
      hasErrorByCategory: hasErrorByCategory ?? this.hasErrorByCategory,
      availableAgencies: availableAgencies ?? this.availableAgencies,
    );
  }

  /// Copy with updates for a single category (used in Cubit)
  HomeDataState copyWithCategory(String category, {
    List<CarPreview>? cars,
    bool? isLoading,
    bool? hasError,
  }) {
    final updatedCarsByCategory = Map<String, List<CarPreview>>.from(carsByCategory);
    if (cars != null) {
      updatedCarsByCategory[category] = cars;
      // Extract unique agencies from cars
      final agencies = cars.map((car) => car.agencyName).toSet();
      return HomeDataState(
        selectedCategory: selectedCategory,
        selectedAgency: selectedAgency,
        carsByCategory: updatedCarsByCategory,
        isLoadingByCategory: _updateMap(isLoadingByCategory, category, isLoading),
        hasErrorByCategory: _updateMap(hasErrorByCategory, category, hasError),
        availableAgencies: {...availableAgencies, ...agencies},
      );
    }

    return HomeDataState(
      selectedCategory: selectedCategory,
      selectedAgency: selectedAgency,
      carsByCategory: updatedCarsByCategory,
      isLoadingByCategory: _updateMap(isLoadingByCategory, category, isLoading),
      hasErrorByCategory: _updateMap(hasErrorByCategory, category, hasError),
      availableAgencies: availableAgencies,
    );
  }

  static Map<String, bool> _updateMap(Map<String, bool> map, String key, bool? value) {
    if (value == null) return map;
    final updated = Map<String, bool>.from(map);
    updated[key] = value;
    return updated;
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
      selectedAgency: null,
      carsByCategory: {for (var cat in categories) cat: []},
      isLoadingByCategory: {for (var cat in categories) cat: false},
      hasErrorByCategory: {for (var cat in categories) cat: false},
      availableAgencies: {},
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeDataState &&
        other.selectedCategory == selectedCategory &&
        other.selectedAgency == selectedAgency &&
        other.carsByCategory.toString() == carsByCategory.toString() &&
        other.isLoadingByCategory.toString() == isLoadingByCategory.toString() &&
        other.hasErrorByCategory.toString() == hasErrorByCategory.toString() &&
        other.availableAgencies == availableAgencies;
  }

  @override
  int get hashCode => Object.hash(
        selectedCategory,
        selectedAgency,
        carsByCategory.toString(),
        isLoadingByCategory.toString(),
        hasErrorByCategory.toString(),
        availableAgencies,
      );
}
