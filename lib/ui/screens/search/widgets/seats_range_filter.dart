import 'package:flutter/material.dart';
import '../../../../generated/l10n/app_localizations.dart';

class SeatsRangeFilter extends StatelessWidget {
  final RangeValues values;
  final ValueChanged<RangeValues> onChanged;

  const SeatsRangeFilter({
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
          AppLocalizations.of(context)!.seatsRange,
          style: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        RangeSlider(
          values: values,
          min: 2,
          max: 9,
          divisions: 7,
          activeColor: theme.colorScheme.primary,
          inactiveColor: theme.colorScheme.primary.withValues(alpha: 0.3),
          labels: RangeLabels(
            '${values.start.toInt()} ${AppLocalizations.of(context)!.seats}',
            '${values.end.toInt()} ${AppLocalizations.of(context)!.seats}',
          ),
          onChanged: onChanged,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${values.start.toInt()} ${AppLocalizations.of(context)!.seats}',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
            Text(
              '${values.end.toInt()} ${AppLocalizations.of(context)!.seats}',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
