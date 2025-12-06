import 'package:flutter/material.dart';
import '../../../../core/constants/constants.dart';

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
          values: values,
          min: 2,
          max: 9,
          divisions: 7,
          activeColor: AppColors.primary,
          inactiveColor: AppColors.primary.withOpacity(0.3),
          labels: RangeLabels(
            '${values.start.toInt()} seats',
            '${values.end.toInt()} seats',
          ),
          onChanged: onChanged,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${values.start.toInt()} seats',
              style: TextStyle(
                color: AppColors.pureWhite.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
            Text(
              '${values.end.toInt()} seats',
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
}

