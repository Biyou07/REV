import 'package:flutter/material.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../Bloc/home_state/home_data_cubit.dart';
import '../../../Bloc/home_state/home_data_state.dart';
import '../../../../core/constants/constants.dart';
import 'home_car_section_controller.dart';

class HomeContentController {
  static Widget buildContent(
      BuildContext context, HomeDataCubit cubit, HomeDataState state) {
    if (state.isLoading) {
      return _buildLoadingState();
    }

    if (state.hasError) {
      return _buildErrorState(cubit);
    }

    return _buildContentWithData(context, cubit, state);
  }

  static Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
      ),
    );
  }

  static Widget _buildErrorState(HomeDataCubit cubit) {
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
          Builder(
            builder: (context) {
              final theme = Theme.of(context);
              return Column(
                children: [
                  Text(
                    AppLocalizations.of(context)!.failedToLoadCars,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => cubit.loadAllCategories(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                    ),
                    child: Text(AppLocalizations.of(context)!.retry),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  static Widget _buildEmptyState() {
    return Center(
      child: Builder(
        builder: (context) {
          return Text(
            AppLocalizations.of(context)!.noCarsAvailable,
            style: TextStyle(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6),
              fontSize: 16,
            ),
          );
        },
      ),
    );
  }

  static Widget _buildContentWithData(
      BuildContext context, HomeDataCubit cubit, HomeDataState state) {
    final sections = cubit.getSectionsToShow();
    final hasAnyCars = sections.any((section) {
      final cars = state.getCars(section['key']!);
      return cars.isNotEmpty;
    });

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // If no cars for the selected category(s), show empty state but keep categories
        if (!hasAnyCars) ...[
          SliverFillRemaining(
            hasScrollBody: false,
            child: _buildEmptyState(),
          ),
        ] else ...[
          // Car sections
          for (final section in sections) ...[
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeCarSectionController.buildCarSection(
                    context: context,
                    cubit: cubit,
                    title: section['title']!,
                    categoryKey: section['key']!,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
          SliverToBoxAdapter(
            child: const SizedBox(height: 80), // Space for navbar
          ),
        ],
      ],
    );
  }
}
