import 'package:flutter/material.dart';
import '../../../core/constants/constants.dart';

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
  String? _selectedTransmission;
  String? _selectedFuelType;
  RangeValues _seatsRange = const RangeValues(2, 9);
  RangeValues _priceRange = const RangeValues(0, 1000);
  String? _selectedType;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    // Initialize year range
    final currentYear = DateTime.now().year;
    _yearRange = RangeValues(1990, currentYear.toDouble());
    // Open keyboard automatically when screen loads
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.white.withOpacity(0.12),
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Input Field
          _buildSearchInput(),
          
          // Filters Section
          Expanded(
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
                  
                  // Transmission Filter
                  _buildDropdownFilter(
                    label: 'Transmission',
                    value: _selectedTransmission,
                    items: const ['Automatic', 'Manual', 'CVT'],
                    onChanged: (value) => setState(() => _selectedTransmission = value),
                  ),
                  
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
                  
                  // Type Filter
                  _buildDropdownFilter(
                    label: 'Type',
                    value: _selectedType,
                    items: const ['Sedan', 'Hatchback', 'SUV', 'Coupe', 'Convertible', 'Wagon'],
                    onChanged: (value) => setState(() => _selectedType = value),
                  ),
                  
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
                  
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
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
            color: AppColors.navbarBackground,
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
          'Price per Day',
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
            '\$${_priceRange.start.toInt()}',
            '\$${_priceRange.end.toInt()}',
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
              '\$${_priceRange.start.toInt()}',
              style: TextStyle(
                color: AppColors.pureWhite.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
            Text(
              '\$${_priceRange.end.toInt()}',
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
          _selectedTransmission = null;
          _selectedFuelType = null;
          _seatsRange = const RangeValues(2, 9);
          _priceRange = const RangeValues(0, 1000);
          _selectedType = null;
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

