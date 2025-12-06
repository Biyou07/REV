import 'package:flutter/material.dart';
import '../../main.dart';
import 'nav_item.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key, required this.currentIndex});

  final int currentIndex; // 0: home, 1: favorites, 2: rentals, 3: profile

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
        target = AppRoutes.userProfile;
        break;
      default:
        target = AppRoutes.home;
    }

    if (ModalRoute.of(context)?.settings.name == target) return;
    Navigator.of(context).pushReplacementNamed(target);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        // If isDark is true, force Colors.black. 
        // Otherwise, use the theme's defined background (Light mode default).
        color: isDark 
            ? Colors.black 
            : (theme.bottomNavigationBarTheme.backgroundColor),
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
                icon: Icons.home,
                label: 'home',
                isSelected: currentIndex == 0,
                onTap: () => _navigate(context, 0),
              ),
              NavItem(
                icon: Icons.favorite,
                label: 'favorite',
                isSelected: currentIndex == 1,
                onTap: () => _navigate(context, 1),
              ),
              NavItem(
                icon: Icons.directions_car,
                label: 'my rentals',
                isSelected: currentIndex == 2,
                onTap: () => _navigate(context, 2),
              ),
              NavItem(
                icon: Icons.person,
                label: 'profile',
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