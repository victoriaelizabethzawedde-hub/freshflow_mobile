import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/notification_provider.dart';
import '../../providers/shopping_provider.dart';
import '../../widgets/common/layout.dart';
import 'home/home_screen.dart';
import 'pantry/pantry_screen.dart';
import 'recipes/recipes_screen.dart';
import 'meal_plan/meal_plan_screen.dart';
import 'profile/profile_screen.dart';

/// Root scaffold with the bottom navigation bar. Each tab keeps its own
/// navigator state via [IndexedStack] so scroll positions persist.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _destinations = [
    _Destination(
      label: 'Home',
      icon: Icons.home_rounded,
      activeIcon: Icons.home_filled,
    ),
    _Destination(
      label: 'Pantry',
      icon: Icons.inventory_2_outlined,
      activeIcon: Icons.inventory_2_rounded,
    ),
    _Destination(
      label: 'Recipes',
      icon: Icons.restaurant_menu_outlined,
      activeIcon: Icons.restaurant_menu_rounded,
    ),
    _Destination(
      label: 'Meal Plan',
      icon: Icons.event_outlined,
      activeIcon: Icons.event_rounded,
    ),
    _Destination(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final shopCount = context.watch<ShoppingProvider>().uncheckedCount;
    final notifCount = context.watch<NotificationProvider>().unreadCount;

    final pages = [
      const HomeScreen(),
      const PantryScreen(),
      const RecipesScreen(),
      const MealPlanScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          border: Border(
            top: BorderSide(color: const Color(0xFFE8EAE8), width: 0.8),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < _destinations.length; i++)
                  _NavTab(
                    destination: _destinations[i],
                    selected: _index == i,
                    badge: i == 0
                        ? notifCount
                        : (i == 3 ? shopCount : 0),
                    onTap: () => setState(() => _index = i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Destination {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _Destination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

class _NavTab extends StatelessWidget {
  final _Destination destination;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  const _NavTab({
    required this.destination,
    required this.selected,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? AppColors.forestGreen : AppColors.textMuted;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  selected ? destination.activeIcon : destination.icon,
                  size: 24,
                  color: color,
                ),
                if (badge > 0)
                  Positioned(
                    right: -10,
                    top: -6,
                    child: CountBadge(count: badge, size: 16),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              destination.label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
