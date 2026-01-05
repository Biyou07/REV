import 'package:flutter/material.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../routes/app_routes.dart';

class HomeHeroController {
  static Widget buildHeroSection(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        // Car Image Background
        Container(
          height: 250,
          width: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('lib/assets/images/truck.jpg'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        // Search Bar Overlay
        Positioned(
          bottom: 20,
          left: 16,
          right: 16,
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).pushNamed(AppRoutes.search);
            },
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsets.only(left: 16, top: 14, bottom: 14),
                      child: Text(
                        AppLocalizations.of(context)!.searchAnywhere,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.search);
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Icon(
                            Icons.search,
                            color: theme.colorScheme.onPrimary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
