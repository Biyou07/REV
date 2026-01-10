import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import '../../generated/l10n/app_localizations.dart';
import 'nav_item.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key, required this.currentIndex});

  final int currentIndex; // 0: home, 1: dashboard, 2:requests , 3:

  void _navigate(BuildContext context, int index) {
    String target;
    switch (index) {
      case 0:
        target = AppRoutes.home;
        break;
      // case 1:
      //   target = AppRoutes.dashboard;
      //   break;
      case 2:
        target = AppRoutes.requests;
        break;
      case 3:
        target = AppRoutes.profile;
        break;
      default:
        target = AppRoutes.home;
    }

    if (ModalRoute.of(context)?.settings.name == target) return;
    Navigator.of(context).pushNamed(target);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color:
            theme.bottomNavigationBarTheme.backgroundColor ??
            theme.colorScheme.surfaceVariant,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              NavItem(
                icon: Icons.home, // or Icons.home_outlined for unselected
                label: l10n.home,
                isSelected: currentIndex == 0,
                onTap: () => _navigate(context, 0),
              ),
              NavItem(
                icon: Icons.dashboard, // or Icons.dashboard_outlined
                label: l10n.dashboard,
                isSelected: currentIndex == 1,
                onTap: () => _navigate(context, 1),
              ),
              NavItem(
                // For "requests" - common icons:
                icon: currentIndex == 2
                    ? Icons.list_alt
                    : Icons.list_alt_outlined, // Good for requests
                // OR: currentIndex == 2 ? Icons.request_page : Icons.request_page_outlined
                // OR: currentIndex == 2 ? Icons.description : Icons.description_outlined
                // OR: currentIndex == 2 ? Icons.assignment : Icons.assignment_outlined
                label: l10n.requests,
                isSelected: currentIndex == 2,
                onTap: () => _navigate(context, 2),
              ),
              NavItem(
                icon: Icons.person, // or Icons.person_outlined
                label: l10n.profile,
                isSelected: currentIndex == 3,
                onTap: () => _navigate(context, 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
