class HomeDataState {
  final Map<String, dynamic> data;

  const HomeDataState({
    required this.data,
  });

  int get selectedIndex => data['selectedIndex'] ?? 0;
  String get selectedCategory => data['selectedCategory'] ?? 'all';
  List<Map<String, dynamic>> get cars => data['cars'] ?? [];
  bool get isLoading => data['isLoading'] ?? false;
  bool get hasError => data['hasError'] ?? false;

  List<Map<String, dynamic>> get filteredCars {
    if (selectedCategory == 'all') return cars;

    String categoryKey =
        selectedCategory == 'events' ? 'marriages/events' : selectedCategory;

    return cars.where((car) {
      final carCategory = (car['category_type'] as String).toLowerCase();
      return carCategory == categoryKey.toLowerCase();
    }).toList();
  }

  Map<String, List<Map<String, dynamic>>> get carsByCategory {
    final categories = {
      'marriages/events': 'Marriages / Events',
      'family': 'Family',
      'vacation': 'Vacation',
    };

    final Map<String, List<Map<String, dynamic>>> result = {};

    for (final entry in categories.entries) {
      final categoryCars = cars.where((car) {
        final carCategory = (car['category_type'] as String).toLowerCase();
        return carCategory == entry.key.toLowerCase();
      }).toList();

      if (categoryCars.isNotEmpty) {
        result[entry.value] = categoryCars;
      }
    }

    return result;
  }

  HomeDataState copyWith(Map<String, dynamic> newData) {
    return HomeDataState(
      data: {...data, ...newData},
    );
  }

  factory HomeDataState.initial() {
    return HomeDataState(
      data: {
        'selectedIndex': 0,
        'selectedCategory': 'all',
        'cars': [],
        'isLoading': false,
        'hasError': false,
      },
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeDataState && other.data.toString() == data.toString();
  }

  @override
  int get hashCode => data.toString().hashCode;
}
