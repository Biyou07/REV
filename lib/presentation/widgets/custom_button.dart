import 'package:flutter/material.dart';
import '../../../../core/constants/constants.dart' as commons;

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.height = 52,
    this.isPrimary = true,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double height;
  final bool isPrimary;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final Color bg = backgroundColor ?? (isPrimary ? commons.AppColors.primary : commons.AppColors.surface.withOpacity(0.9));
    final Color fg = foregroundColor ?? (isPrimary ? commons.AppColors.textOnPrimary : commons.AppColors.pureWhite);

    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          shape: const StadiumBorder(),
          elevation: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
        onPressed: onPressed,
        child: icon == null
            ? Text(label)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon!,
                  const SizedBox(width: 8),
                  Text(label),
                ],
              ),
      ),
    );
  }
}


