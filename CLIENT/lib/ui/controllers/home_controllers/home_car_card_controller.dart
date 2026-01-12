import 'package:flutter/material.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../data/models/car_model.dart';
import 'home_navigation_controller.dart';

class HomeCarCardController {
  static String _formatPrice(
      BuildContext context, double price, int numOfDays) {
    final localizations = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final priceStr = price.toStringAsFixed(0);
    final currency = localizations.dzd;
    final forText = localizations.forText;
    final dayLabel = numOfDays == 1 ? localizations.day : localizations.days;

    if (numOfDays == 1) {
      // For singular: "for a day" / "pour un jour" / "ليوم واحد"
      if (locale == 'ar') {
        return '$priceStr $currency $forText $dayLabel';
      } else if (locale == 'fr') {
        return '$priceStr $currency $forText un $dayLabel';
      } else {
        return '$priceStr $currency $forText a $dayLabel';
      }
    } else {
      // For plural: keep number position as before
      return locale == 'ar'
          ? '$priceStr $currency $forText $numOfDays $dayLabel'
          : '$priceStr $currency $forText $numOfDays $dayLabel';
    }
  }

  static Widget buildCarCard(BuildContext context, CarPreview car) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => HomeNavigationController.navigateToCarDetails(context, car),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 220,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Car Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: car.mainImage != null
                  ? Image.network(
                      car.mainImage!,
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 140,
                          color: theme.colorScheme.surfaceVariant,
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 140,
                        color: theme.colorScheme.surfaceVariant,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.image_not_supported,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.54),
                        ),
                      ),
                      cacheWidth: 440,
                      cacheHeight: 280,
                    )
                  : Container(
                      height: 140,
                      color: theme.colorScheme.surfaceVariant,
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.image_not_supported,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.54),
                      ),
                    ),
            ),
            // Car Details
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${car.brand} ${car.model} ${car.year}',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatPrice(context, car.price, car.numOfDays),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: theme.colorScheme.primary,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        car.avgRating.toStringAsFixed(1),
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${car.numReviews})',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    car.agencyName,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
