import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Bloc/home_data_cubit.dart';
import '../../../Bloc/home_data_state.dart';
import '../../../core/constants/constants.dart';
import '../../controllers/home_controllers/home_car_card_controller.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  // Filter values
  String? _selectedBrand;
  String? _selectedModel;
  late RangeValues _yearRange;
  String? _selectedFuelType;
  RangeValues _seatsRange = const RangeValues(2, 9);
  RangeValues _priceRange = const RangeValues(0, 1000);
  String? _selectedCategory;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    final currentYear = DateTime.now().year;
    _yearRange = RangeValues(1990, currentYear.toDouble());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _getFilteredCars(HomeDataState state) {
    List<Map<String, dynamic>> cars = List.from(state.cars);

    // Search query filter
    final query = _searchController.text.toLowerCase().trim();
    if (query.isNotEmpty) {
      cars = cars.where((car) {
        final make = (car['car_make'] as String? ?? '').toLowerCase();
        final model = (car['car_model'] as String? ?? '').toLowerCase();
        final title = '$make $model'.toLowerCase();
        return title.contains(query);
      }).toList();
    }

    // Brand filter
    if (_selectedBrand != null) {
      cars = cars.where((car) {
        return (car['car_make'] as String?)?.toLowerCase() ==
            _selectedBrand!.toLowerCase();
      }).toList();
    }

    // Model filter
    if (_selectedModel != null) {
      cars = cars.where((car) {
        return (car['car_model'] as String?)?.toLowerCase() ==
            _selectedModel!.toLowerCase();
      }).toList();
    }

    // Year range filter
    cars = cars.where((car) {
      final year = car['car_year'] as int? ?? 0;
      return year >= _yearRange.start && year <= _yearRange.end;
    }).toList();

    // Fuel type filter
    if (_selectedFuelType != null) {
      cars = cars.where((car) {
        final powerType = (car['power_type'] as String? ?? '').toLowerCase();
        final fuelMap = {
          'Petrol': 'gasoline',
          'Diesel': 'diesel',
          'Electric': 'electric',
          'Hybrid': 'hybrid',
        };
        return powerType == fuelMap[_selectedFuelType]?.toLowerCase();
      }).toList();
    }

    // Seats range filter
    cars = cars.where((car) {
      final seats = car['seating_capacity'] as int? ?? 0;
      return seats >= _seatsRange.start && seats <= _seatsRange.end;
    }).toList();

    // Price range filter
    cars = cars.where((car) {
      final pricing = car['pricing'] as List<dynamic>? ?? [];
      if (pricing.isEmpty) return false;
      final minPrice = pricing
          .map((p) => (p['price'] as num).toDouble())
          .reduce((a, b) => a < b ? a : b);
      return minPrice >= _priceRange.start && minPrice <= _priceRange.end;
    }).toList();

    // Category filter
    if (_selectedCategory != null) {
      final categoryMap = {
        'Economy': 'vacation',
        'Luxury': 'marriages/events',
        'Sports': 'family',
        'Family': 'family',
        'Business': 'marriages/events',
      };
      final categoryKey = categoryMap[_selectedCategory] ?? '';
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

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeDataCubit()..loadCars(),
      child: Scaffold(
        backgroundColor: AppColors.pureBlack,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: AppColors.pureBlack,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.pureWhite,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Search Cars',
            style: TextStyle(
              color: AppColors.pureWhite,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                _showFilters ? Icons.filter_list : Icons.filter_list_outlined,
                color: AppColors.pureWhite,
              ),
              onPressed: () {
                setState(() {
                  _showFilters = !_showFilters;
                });
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              height: 1,
              color: Colors.white.withOpacity(0.12),
            ),
          ),
        ),
        body: BlocBuilder<HomeDataCubit, HomeDataState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              );
            }

            if (state.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load cars',
                      style: TextStyle(
                        color: AppColors.pureWhite.withOpacity(0.8),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<HomeDataCubit>().loadCars(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final filteredCars = _getFilteredCars(state);
            final cubit = context.read<HomeDataCubit>();

            return Column(
              children: [
                // Search Input Field
                _buildSearchInput(),
                
                // Filters Section (collapsible)
                if (_showFilters)
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.5,
                      ),
                      child: _buildFiltersSection(),
                    ),
                  ),

                // Results Section
                Expanded(
                  child: filteredCars.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 80,
                                color: AppColors.pureWhite.withOpacity(0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No cars found',
                                style: TextStyle(
                                  color: AppColors.pureWhite.withOpacity(0.6),
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Try adjusting your search or filters',
                                style: TextStyle(
                                  color: AppColors.pureWhite.withOpacity(0.4),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredCars.length,
                          itemBuilder: (context, index) {
                            final car = filteredCars[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: HomeCarCardController.buildCarCard(
                                context,
                                cubit,
                                car,
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchInput() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navbarBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        style: const TextStyle(color: AppColors.pureWhite),
        decoration: InputDecoration(
          hintText: 'Search cars...',
          hintStyle: TextStyle(
            color: AppColors.pureWhite.withOpacity(0.5),
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.pureWhite,
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: AppColors.pureWhite.withOpacity(0.7),
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                    });
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        onChanged: (value) => setState(() {}),
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      color: AppColors.navbarBackground,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionTitle('Filters'),
            const SizedBox(height: 16),
            
            // Brand Filter
            _buildDropdownFilter(
              label: 'Brand',
              value: _selectedBrand,
              items: const ['Toyota', 'Honda', 'BMW', 'Mercedes', 'Audi', 'Volvo', 'Ford', 'Nissan'],
              onChanged: (value) => setState(() => _selectedBrand = value),
            ),
            
            const SizedBox(height: 16),
            
            // Model Filter
            _buildDropdownFilter(
              label: 'Model',
              value: _selectedModel,
              items: const ['Camry', 'Civic', 'X5', 'C-Class', 'A4', 'XC90', 'F-150', 'Altima'],
              onChanged: (value) => setState(() => _selectedModel = value),
            ),
            
            const SizedBox(height: 16),
            
            // Year Range Filter
            _buildYearRangeFilter(),
            
            const SizedBox(height: 16),
            
            // Fuel Type Filter
            _buildDropdownFilter(
              label: 'Fuel Type',
              value: _selectedFuelType,
              items: const ['Petrol', 'Diesel', 'Electric', 'Hybrid'],
              onChanged: (value) => setState(() => _selectedFuelType = value),
            ),
            
            const SizedBox(height: 16),
            
            // Seats Range Filter
            _buildSeatsRangeFilter(),
            
            const SizedBox(height: 16),
            
            // Price Range Filter
            _buildPriceRangeFilter(),
            
            const SizedBox(height: 16),
            
            // Category Filter
            _buildDropdownFilter(
              label: 'Category',
              value: _selectedCategory,
              items: const ['Economy', 'Luxury', 'Sports', 'Family', 'Business'],
              onChanged: (value) => setState(() => _selectedCategory = value),
            ),
            
            const SizedBox(height: 24),
            
            // Clear Filters Button
            _buildClearFiltersButton(),
            
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.pureWhite,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.pureWhite.withOpacity(0.8),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.pureBlack,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
            ),
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            dropdownColor: AppColors.navbarBackground,
            style: const TextStyle(
              color: AppColors.pureWhite,
              fontSize: 14,
            ),
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.pureWhite.withOpacity(0.7),
            ),
            items: [
              DropdownMenuItem<String>(
                value: null,
                child: Text(
                  'Select $label',
                  style: TextStyle(
                    color: AppColors.pureWhite.withOpacity(0.5),
                  ),
                ),
              ),
              ...items.map((item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  )),
            ],
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildYearRangeFilter() {
    final currentYear = DateTime.now().year;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Year Range',
          style: TextStyle(
            color: AppColors.pureWhite.withOpacity(0.8),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        RangeSlider(
          values: _yearRange,
          min: 1990,
          max: currentYear.toDouble(),
          divisions: currentYear - 1990,
          activeColor: AppColors.primary,
          inactiveColor: AppColors.primary.withOpacity(0.3),
          labels: RangeLabels(
            _yearRange.start.toInt().toString(),
            _yearRange.end.toInt().toString(),
          ),
          onChanged: (RangeValues values) {
            setState(() {
              _yearRange = values;
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _yearRange.start.toInt().toString(),
              style: TextStyle(
                color: AppColors.pureWhite.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
            Text(
              _yearRange.end.toInt().toString(),
              style: TextStyle(
                color: AppColors.pureWhite.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSeatsRangeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Seats Range',
          style: TextStyle(
            color: AppColors.pureWhite.withOpacity(0.8),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        RangeSlider(
          values: _seatsRange,
          min: 2,
          max: 9,
          divisions: 7,
          activeColor: AppColors.primary,
          inactiveColor: AppColors.primary.withOpacity(0.3),
          labels: RangeLabels(
            '${_seatsRange.start.toInt()} seats',
            '${_seatsRange.end.toInt()} seats',
          ),
          onChanged: (RangeValues values) {
            setState(() {
              _seatsRange = values;
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_seatsRange.start.toInt()} seats',
              style: TextStyle(
                color: AppColors.pureWhite.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
            Text(
              '${_seatsRange.end.toInt()} seats',
              style: TextStyle(
                color: AppColors.pureWhite.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceRangeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Price per Day (DA)',
          style: TextStyle(
            color: AppColors.pureWhite.withOpacity(0.8),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        RangeSlider(
          values: _priceRange,
          min: 0,
          max: 1000,
          divisions: 50,
          activeColor: AppColors.primary,
          inactiveColor: AppColors.primary.withOpacity(0.3),
          labels: RangeLabels(
            '${_priceRange.start.toInt()} DA',
            '${_priceRange.end.toInt()} DA',
          ),
          onChanged: (RangeValues values) {
            setState(() {
              _priceRange = values;
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_priceRange.start.toInt()} DA',
              style: TextStyle(
                color: AppColors.pureWhite.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
            Text(
              '${_priceRange.end.toInt()} DA',
              style: TextStyle(
                color: AppColors.pureWhite.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildClearFiltersButton() {
    return OutlinedButton(
      onPressed: () {
        setState(() {
          final currentYear = DateTime.now().year;
          _selectedBrand = null;
          _selectedModel = null;
          _yearRange = RangeValues(1990, currentYear.toDouble());
          _selectedFuelType = null;
          _seatsRange = const RangeValues(2, 9);
          _priceRange = const RangeValues(0, 1000);
          _selectedCategory = null;
          _searchController.clear();
        });
      },
      style: OutlinedButton.styleFrom(
        side: BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      child: Text(
        'Clear All Filters',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
