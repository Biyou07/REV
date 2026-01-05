import 'package:flutter/material.dart';
import '../../../../generated/l10n/app_localizations.dart';

class PriceRangeFilter extends StatelessWidget {
  final RangeValues values;
  final ValueChanged<RangeValues> onChanged;

  const PriceRangeFilter({
    super.key,
    required this.values,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.pricePerDay,
          style: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        RangeSlider(
          values: values,
          min: 0,
          max: 1000,
          divisions: 50,
          activeColor: theme.colorScheme.primary,
          inactiveColor: theme.colorScheme.primary.withValues(alpha: 0.3),
          labels: RangeLabels(
            '${values.start.toInt()} ${AppLocalizations.of(context)!.dzd}',
            '${values.end.toInt()} ${AppLocalizations.of(context)!.dzd}',
          ),
          onChanged: onChanged,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${values.start.toInt()} ${AppLocalizations.of(context)!.dzd}',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.87),
                fontSize: 12,
              ),
            ),
            Text(
              '${values.end.toInt()} ${AppLocalizations.of(context)!.dzd}',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.87),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
