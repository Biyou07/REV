import 'package:flutter/material.dart';
import '../../../Bloc/home_state/home_data_cubit.dart';
import '../../../Bloc/home_state/home_data_state.dart';
import '../../../../core/constants/constants.dart';
import '../../../../generated/l10n/app_localizations.dart';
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

    final sections = cubit.getSectionsToShow();
    final hasAnyCars = sections.any((section) {
      final cars = state.getCars(section['key']!);
      return cars.isNotEmpty;
    });

    if (!hasAnyCars) {
      return _buildEmptyState();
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
              final l10n = AppLocalizations.of(context)!;
              return Column(
                children: [
                  Text(
                    l10n.failedToLoadCars,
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
                    child: Text(l10n.retryAction),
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
          final l10n = AppLocalizations.of(context)!;
          return Text(
            l10n.noCarsAvailable,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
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

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final section in sections) ...[
            HomeCarSectionController.buildCarSection(
              context: context,
              cubit: cubit,
              title: section['title']!,
              categoryKey: section['key']!,
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 80), // Space for navbar
        ],
      ),
    );
  }
}