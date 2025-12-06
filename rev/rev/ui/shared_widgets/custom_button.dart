import 'package:flutter/material.dart';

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
    final theme = Theme.of(context);
    
    final Color bg = backgroundColor ?? 
        (isPrimary 
            ? theme.colorScheme.primary 
            : theme.colorScheme.surface);
    
    final Color fg = foregroundColor ?? 
        (isPrimary 
            ? theme.colorScheme.onPrimary 
            : theme.colorScheme.onSurface);

    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg.withValues(alpha: 0.3),
          disabledForegroundColor: fg.withValues(alpha: 0.5),
          shape: const StadiumBorder(),
          elevation: 0,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.hovered) || states.contains(WidgetState.pressed)) {
              return bg.withValues(alpha: 0.1);
            }
            return Colors.transparent;
          }),
        ),
        onPressed: onPressed,
        child: icon == null
            ? Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    DefaultTextStyle(
                      style: TextStyle(color: fg),
                      child: icon!,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}


