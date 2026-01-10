import 'package:flutter/material.dart';
import '../../../../core/constants.dart';

class CarFilterChip extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final void Function(String) onChanged;
  final String Function(String)? labelBuilder;

  const CarFilterChip({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.labelBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (context) {
        return options.map((option) {
          return PopupMenuItem(
            value: option,
            child: Text(
              labelBuilder != null ? labelBuilder!(option) : option,
              style: TextStyle(
                color: value == option
                    ? AppColors.primary
                    : AppColors.textPrimary,
                fontWeight: value == option
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          );
        }).toList();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: value == 'All' ? Colors.transparent : AppColors.primary,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value == 'All'
                  ? label
                  : (labelBuilder != null ? labelBuilder!(value) : value),
              style: TextStyle(
                color: value == 'All'
                    ? AppColors.textSecondary
                    : AppColors.primary,
                fontWeight: value == 'All'
                    ? FontWeight.normal
                    : FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: value == 'All'
                  ? AppColors.textSecondary
                  : AppColors.primary,
            ),
          ],
        ),
      ),
                  ? AppColors.primary
                  : AppColors.textPrimary,
              fontWeight: option == value ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        );
      }).toList(),
    );
  }
}
