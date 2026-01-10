import 'package:flutter/material.dart';
import '../../../Bloc/home_state/home_data_cubit.dart';
import '../../../Bloc/home_state/home_data_state.dart';

class HomeCategoryController {
  static Widget buildCategorySection(HomeDataCubit cubit, HomeDataState state) {
    // Get category title map from cubit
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

    // Create list with 'all' first, then all categories
    final categories = [
      {'key': 'all', 'title': 'All'},
      ...categoryTitleMap.entries.map((e) => {'key': e.key, 'title': e.value}),
    ];

    return Column(
      children: [
        // Category Filter
        Container(
          height: 60,
          margin: const EdgeInsets.symmetric(vertical: 16),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final catKey = category['key']!;
              final catTitle = category['title']!;
              final isSelected = state.selectedCategory == catKey;
              return Container(
                margin: const EdgeInsets.only(right: 12),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => cubit.selectCategory(catKey),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context).colorScheme.surface
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Builder(
                        builder: (context) {
                          final theme = Theme.of(context);
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.directions_car,
                                color: isSelected
                                    ? theme.colorScheme.onSurface
                                    : theme.colorScheme.onSurface
                                        .withValues(alpha: 0.7),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                catTitle,
                                style: TextStyle(
                                  color: isSelected
                                      ? theme.colorScheme.onSurface
                                      : theme.colorScheme.onSurface
                                          .withValues(alpha: 0.7),
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}