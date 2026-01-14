import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../generated/l10n/app_localizations.dart';
import '../../routes/app_routes.dart';
import '../../Bloc/notifications_state/notifications_cubit.dart';
import '../../Bloc/notifications_state/notifications_state.dart';
import 'nav_item.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key, required this.currentIndex});

  final int
      currentIndex; // 0: home, 1: favorites, 2: rentals, 3: notifications, 4: profile

  void _navigate(BuildContext context, int index) {
    String target;
    switch (index) {
      case 0:
        target = AppRoutes.home;
        break;
      case 1:
        target = AppRoutes.myFavorites;
        break;
      case 2:
        target = AppRoutes.myRentals;
        break;
      case 3:
        target = AppRoutes.notifications;
        break;
      case 4:
        target = AppRoutes.userProfile;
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
    return Container(
      decoration: BoxDecoration(
        color: theme.bottomNavigationBarTheme.backgroundColor ??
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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: NavItem(
                  icon: Icons.home,
                  label: AppLocalizations.of(context)!.home,
                  isSelected: currentIndex == 0,
                  onTap: () => _navigate(context, 0),
                ),
              ),
              Expanded(
                child: NavItem(
                  icon: Icons.favorite,
                  label: AppLocalizations.of(context)!.favorite,
                  isSelected: currentIndex == 1,
                  onTap: () => _navigate(context, 1),
                ),
              ),
              Expanded(
                child: NavItem(
                  icon: Icons.directions_car,
                  label: AppLocalizations.of(context)!.myRentals,
                  isSelected: currentIndex == 2,
                  onTap: () => _navigate(context, 2),
                ),
              ),
              // Notifications with badge
              BlocBuilder<NotificationsCubit, NotificationsState>(
                builder: (context, state) {
                  final unreadCount = state.unreadCount;
                  return Expanded(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        NavItem(
                          icon: Icons.notifications,
                          label: AppLocalizations.of(context)!.notifications,
                          isSelected: currentIndex == 3,
                          onTap: () => _navigate(context, 3),
                        ),
                        // Badge for unread count
                        if (unreadCount > 0)
                          Positioned(
                            right: 8,
                            top: -2,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.error,
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              child: Text(
                                unreadCount > 99
                                    ? '99+'
                                    : unreadCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
              Expanded(
                child: NavItem(
                  icon: Icons.person,
                  label: AppLocalizations.of(context)!.profile,
                  isSelected: currentIndex == 4,
                  onTap: () => _navigate(context, 4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
