import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../Bloc/search_cubit/search_cubit.dart';
import '../../../../Bloc/search_cubit/search_state.dart';
import '../../../../core/constants/constants.dart';
import 'dropdown_filter.dart';
import 'year_range_filter.dart';
import 'seats_range_filter.dart';
import 'price_range_filter.dart';
import 'clear_filters_button.dart';

class FiltersSection extends StatelessWidget {
  const FiltersSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.navbarBackground,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<SearchCubit, SearchState>(
          builder: (context, state) {
            final cubit = context.read<SearchCubit>();
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionTitle('Filters'),
                const SizedBox(height: 16),
                
                // Brand Filter
                DropdownFilter(
                  label: 'Brand',
                  value: state.selectedBrand,
                  items: const ['Toyota', 'Honda', 'BMW', 'Mercedes', 'Audi', 'Volvo', 'Ford', 'Nissan'],
                  onChanged: (value) => cubit.updateBrand(value),
                ),
                
                const SizedBox(height: 16),
                
                // Model Filter
                DropdownFilter(
                  label: 'Model',
                  value: state.selectedModel,
                  items: const ['Camry', 'Civic', 'X5', 'C-Class', 'A4', 'XC90', 'F-150', 'Altima'],
                  onChanged: (value) => cubit.updateModel(value),
                ),
                
                const SizedBox(height: 16),
                
                // Year Range Filter
                YearRangeFilter(
                  values: state.yearRange,
                  onChanged: (values) => cubit.updateYearRange(values),
                ),
                
                const SizedBox(height: 16),
                
                // Fuel Type Filter
                DropdownFilter(
                  label: 'Fuel Type',
                  value: state.selectedFuelType,
                  items: const ['Petrol', 'Diesel', 'Electric', 'Hybrid'],
                  onChanged: (value) => cubit.updateFuelType(value),
                ),
                
                const SizedBox(height: 16),
                
                // Seats Range Filter
                SeatsRangeFilter(
                  values: state.seatsRange,
                  onChanged: (values) => cubit.updateSeatsRange(values),
                ),
                
                const SizedBox(height: 16),
                
                // Price Range Filter
                PriceRangeFilter(
                  values: state.priceRange,
                  onChanged: (values) => cubit.updatePriceRange(values),
                ),
                
                const SizedBox(height: 16),
                
                // Category Filter
                DropdownFilter(
                  label: 'Category',
                  value: state.selectedCategory,
                  items: const ['Economy', 'Luxury', 'Sports', 'Family', 'Business'],
                  onChanged: (value) => cubit.updateCategory(value),
                ),
                
                const SizedBox(height: 24),
                
                // Clear Filters Button
                ClearFiltersButton(
                  onPressed: () => cubit.clearFilters(),
                ),
                
                const SizedBox(height: 8),
              ],
            );
          },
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
}

