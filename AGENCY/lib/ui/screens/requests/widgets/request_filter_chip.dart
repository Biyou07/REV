import 'package:flutter/material.dart';
import '../../../../core/constants.dart';

class RequestFilterChip extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final Function(String) onChanged;
  final String Function(String)? labelBuilder;

  const RequestFilterChip({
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
      onSelected: onChanged,
      color: AppColors.surfaceVariant,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Text(
                '$label: ${labelBuilder != null ? labelBuilder!(value) : value}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.arrow_drop_down,
              color: AppColors.primary,
              size: 20,
            ),
          ],
        ),
      ),
      itemBuilder: (context) => options
          .map(
            (option) => PopupMenuItem(
              value: option,
              child: Text(
                labelBuilder != null ? labelBuilder!(option) : option,
                style: const TextStyle(color: AppColors.textPrimary),
              ),
            ),
          )
          .toList(),
    );
  }
}
