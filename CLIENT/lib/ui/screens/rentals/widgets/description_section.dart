import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../Bloc/car_details_cubit/car_details_cubit.dart';
import '../../../../Bloc/car_details_cubit/car_details_state.dart';

class DescriptionSection extends StatelessWidget {
  const DescriptionSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CarDetailsCubit, CarDetailsState>(
      builder: (context, state) {
        final description = state.carDetails?.description ??
            AppLocalizations.of(context)!.noDescription;
        final pricingTiers = state.carDetails?.pricingTiers;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.description,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
                fontSize: 14,
                height: 1.5,
              ),
            ),

            // Pricing Tiers Section
            if (pricingTiers != null && pricingTiers.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                AppLocalizations.of(context)!.pricing,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.3),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: _buildPricingRows(context, pricingTiers),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  List<Widget> _buildPricingRows(
      BuildContext context, Map<String, double> pricingTiers) {
    final theme = Theme.of(context);
    final entries = pricingTiers.entries.toList()
      ..sort((a, b) => int.parse(a.key).compareTo(int.parse(b.key)));

    List<Widget> rows = [];

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final days = int.parse(entry.key);
      final totalPrice = entry.value; // already normalized to double
      final dailyRate = totalPrice / days;

      rows.add(
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  days == 1
                      ? '1 ${AppLocalizations.of(context)!.day}'
                      : '$days ${AppLocalizations.of(context)!.days}',
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${totalPrice.toStringAsFixed(0)} DZD',
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '(${dailyRate.toStringAsFixed(0)} DZD/day)',
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      );

      // Add divider between rows except for the last one
      if (i < entries.length - 1) {
        rows.add(const SizedBox(height: 8));
        rows.add(Divider(
          color: theme.colorScheme.primary.withValues(alpha: 0.2),
          height: 1,
        ));
        rows.add(const SizedBox(height: 8));
      }
    }

    return rows;
  }
}
