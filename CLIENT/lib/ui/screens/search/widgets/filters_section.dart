import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../Bloc/search_cubit/search_cubit.dart';
import '../../../../Bloc/search_cubit/search_state.dart';
import '../../../../Bloc/home_state/home_data_state.dart';
import '../../../../Bloc/home_state/home_data_cubit.dart';
import 'dropdown_filter.dart';
import 'year_range_filter.dart';
import 'seats_range_filter.dart';
import 'price_range_filter.dart';
import 'clear_filters_button.dart';
import '../../../../generated/l10n/app_localizations.dart';

class FiltersSection extends StatelessWidget {
  const FiltersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surfaceVariant,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<SearchCubit, SearchState>(
          builder: (context, state) {
            final cubit = context.read<SearchCubit>();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionTitle(
                    context, AppLocalizations.of(context)!.filters),
                const SizedBox(height: 16),

                // Brand Filter
                DropdownFilter(
                  label: AppLocalizations.of(context)!.brand,
                  value: state.selectedBrand,
                  items: const [
                    'Toyota',
                    'Honda',
                    'BMW',
                    'Mercedes',
                    'Audi',
                    'Volvo',
                    'Ford',
                    'Nissan'
                  ],
                  onChanged: (value) => cubit.updateBrand(value),
                ),

                const SizedBox(height: 16),

                // Model Filter
                DropdownFilter(
                  label: AppLocalizations.of(context)!.model,
                  value: state.selectedModel,
                  items: const [
                    'Camry',
                    'Civic',
                    'X5',
                    'C-Class',
                    'A4',
                    'XC90',
                    'F-150',
                    'Altima'
                  ],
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
                  label: AppLocalizations.of(context)!.fuelType,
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
                  label: AppLocalizations.of(context)!.category,
                  value: state.selectedCategory,
                  items: const [
                    'Economy',
                    'Luxury',
                    'Sports',
                    'Family',
                    'Business'
                  ],
                  onChanged: (value) => cubit.updateCategory(value),
                ),

                const SizedBox(height: 16),

                // Agency Filter
                BlocBuilder<HomeDataCubit, HomeDataState>(
                  builder: (context, homeState) {
                    // Get all unique agencies from available cars
                    final agencies = homeState.availableAgencies.toList();
                    agencies.sort();

                    return DropdownFilter(
                      label: AppLocalizations.of(context)!.agency,
                      value: state.selectedAgency,
                      items: [
                        'all',
                        ...agencies,
                      ],
                      onChanged: (value) =>
                          cubit.updateAgency(value == 'all' ? null : value),
                    );
                  },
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

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: TextStyle(
        color: theme.colorScheme.onSurface,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
