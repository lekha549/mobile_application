import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../utils/responsive.dart';
import 'stocka_logo_mark.dart';

class NavDestinationItem {
  const NavDestinationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
}

class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.body,
    this.floatingActionButton,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavDestinationItem> destinations;
  final Widget body;
  final Widget? floatingActionButton;

  Widget _buildBadgedIcon(IconData icon, int count) {
    if (count <= 0) return Icon(icon);
    return Badge(
      backgroundColor: AppColors.danger,
      label: Text(count > 99 ? '99+' : '$count'),
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ScreenSizeClass sizeClass = Responsive.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    if (sizeClass == ScreenSizeClass.compact) {
      return Scaffold(
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.cardLight,
            border: Border(
              top: BorderSide(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.primaryLight.withValues(alpha: isDark ? 0.25 : 0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: onDestinationSelected,
            destinations: destinations
                .map(
                  (NavDestinationItem d) => NavigationDestination(
                    icon: _buildBadgedIcon(d.icon, d.badgeCount),
                    selectedIcon: _buildBadgedIcon(d.selectedIcon, d.badgeCount),
                    label: d.label,
                  ),
                )
                .toList(),
          ),
        ),
      );
    }

    final bool extended = sizeClass == ScreenSizeClass.expanded;

    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: Row(
        children: <Widget>[
          SafeArea(
            child: NavigationRail(
              selectedIndex: currentIndex,
              onDestinationSelected: onDestinationSelected,
              extended: extended,
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const StockaLogoMark(size: 42),
                    if (extended) ...<Widget>[
                      const SizedBox(width: 10),
                      Text(
                        AppConstants.appName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              destinations: destinations
                  .map(
                    (NavDestinationItem d) => NavigationRailDestination(
                      icon: _buildBadgedIcon(d.icon, d.badgeCount),
                      selectedIcon:
                          _buildBadgedIcon(d.selectedIcon, d.badgeCount),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
          ),
          VerticalDivider(
            width: 1,
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
