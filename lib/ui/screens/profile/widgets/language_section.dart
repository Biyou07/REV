import 'package:flutter/material.dart';
import '../../../../generated/l10n/app_localizations.dart';

class LanguageSection extends StatelessWidget {
  final Locale currentLocale;
  final Function(Locale) onLanguageChanged;

  const LanguageSection({
    required this.currentLocale,
    required this.onLanguageChanged,
  });

  String _getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return 'العربية'; // Arabic
      case 'fr':
        return 'Français'; // French
      case 'en':
      default:
        return 'English';
    }
  }

  IconData _getLanguageIcon(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return Icons.translate;
      case 'fr':
        return Icons.language;
      case 'en':
      default:
        return Icons.language;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.translate,
                  color: primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                AppLocalizations.of(context)!.language,
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LanguageOption(
            label: _getLanguageName('en'),
            nativeLabel: AppLocalizations.of(context)!.english,
            icon: _getLanguageIcon('en'),
            languageCode: 'en',
            isSelected: currentLocale.languageCode == 'en',
            onTap: () => onLanguageChanged(const Locale('en')),
          ),
          const SizedBox(height: 12),
          LanguageOption(
            label: _getLanguageName('ar'),
            nativeLabel: 'العربية',
            icon: _getLanguageIcon('ar'),
            languageCode: 'ar',
            isSelected: currentLocale.languageCode == 'ar',
            onTap: () => onLanguageChanged(const Locale('ar')),
          ),
          const SizedBox(height: 12),
          LanguageOption(
            label: _getLanguageName('fr'),
            nativeLabel: AppLocalizations.of(context)!.french,
            icon: _getLanguageIcon('fr'),
            languageCode: 'fr',
            isSelected: currentLocale.languageCode == 'fr',
            onTap: () => onLanguageChanged(const Locale('fr')),
          ),
        ],
      ),
    );
  }
}

class LanguageOption extends StatelessWidget {
  final String label;
  final String nativeLabel;
  final IconData icon;
  final String languageCode;
  final bool isSelected;
  final VoidCallback onTap;

  const LanguageOption({
    required this.label,
    required this.nativeLabel,
    required this.icon,
    required this.languageCode,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final onSurface = theme.colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? primaryColor : onSurface.withValues(alpha: 0.1),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? primaryColor.withValues(alpha: 0.3)
                    : onSurface.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isSelected ? primaryColor : onSurface,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nativeLabel,
                    style: TextStyle(
                      color: onSurface,
                      fontSize: 16,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      color: onSurface.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: primaryColor,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
