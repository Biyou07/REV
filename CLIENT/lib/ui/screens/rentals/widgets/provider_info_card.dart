import 'package:flutter/material.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../routes/app_routes.dart';

class ProviderInfoCard extends StatelessWidget {
  final String agencyName;
  final double rating;
  final int? reviewsCount;
  final String? agencyEmail;
  final String? agencyPhone;
  final String? agencyAddress;

  const ProviderInfoCard({
    super.key,
    required this.agencyName,
    required this.rating,
    this.reviewsCount,
    this.agencyEmail,
    this.agencyPhone,
    this.agencyAddress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        Navigator.of(context)
            .pushNamed(AppRoutes.search, arguments: agencyName);
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.car_rental,
                color: theme.colorScheme.onSurface, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    agencyName,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.of(context)!.rentalProvider,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                  ),
                  if (agencyEmail != null ||
                      agencyPhone != null ||
                      agencyAddress != null) ...[
                    const SizedBox(height: 8),
                    if (agencyEmail != null)
                      Row(
                        children: [
                          Icon(Icons.email_outlined,
                              size: 14,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.6)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              agencyEmail!,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    if (agencyPhone != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(Icons.phone_outlined,
                                size: 14,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.6)),
                            const SizedBox(width: 6),
                            Text(
                              agencyPhone!,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (agencyAddress != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.location_on_outlined,
                                size: 14,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.6)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                agencyAddress!,
                                style: TextStyle(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.7),
                                  fontSize: 12,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Text(
                      '${rating.toStringAsFixed(1)} / 5.0',
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.star,
                      color: theme.colorScheme.primary,
                      size: 16,
                    ),
                  ],
                ),
                if (reviewsCount != null)
                  Text(
                    '$reviewsCount ${AppLocalizations.of(context)!.reviews}',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
