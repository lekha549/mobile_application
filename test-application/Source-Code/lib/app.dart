import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/responsive_scaffold.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/inventory/presentation/controllers/inventory_controller.dart';
import 'features/inventory/presentation/pages/alerts_page.dart';
import 'features/inventory/presentation/pages/dashboard_page.dart';
import 'features/inventory/presentation/pages/product_form_page.dart';
import 'features/inventory/presentation/pages/products_page.dart';
import 'features/profile/presentation/pages/profile_page.dart';
import 'features/safety/presentation/pages/safety_guide_page.dart';
import 'features/settings/presentation/controllers/settings_controller.dart';
import 'features/splash/presentation/pages/splash_page.dart';

/// Root entry widget that displays the animated Stocka splash screen while
/// bootstrapping the offline database, auth session, and preferences, then
/// routes to [LoginPage] (if signed out) or the main inventory workspace.
class StockaLaunchApp extends StatefulWidget {
  const StockaLaunchApp({
    super.key,
    this.bootstrapTask,
    this.minSplashDuration = const Duration(milliseconds: 2400),
  });

  final Future<AppDependencies> Function()? bootstrapTask;
  final Duration minSplashDuration;

  @override
  State<StockaLaunchApp> createState() => _StockaLaunchAppState();
}

class _StockaLaunchAppState extends State<StockaLaunchApp> {
  AppDependencies? _dependencies;

  void _handleReady(AppDependencies dependencies) {
    setState(() => _dependencies = dependencies);
  }

  @override
  Widget build(BuildContext context) {
    final AppDependencies? deps = _dependencies;

    if (deps != null) {
      return StockaApp(
        dependencies: deps,
        animateEntrance: true,
        requireAuth: true,
      );
    }

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: SplashPage(
        onReady: _handleReady,
        bootstrapTask: widget.bootstrapTask,
        minDisplayDuration: widget.minSplashDuration,
      ),
    );
  }
}

class StockaApp extends StatelessWidget {
  const StockaApp({
    super.key,
    required this.dependencies,
    this.animateEntrance = false,
    this.requireAuth = false,
  });

  final AppDependencies dependencies;
  final bool animateEntrance;
  final bool requireAuth;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>.value(
          value: dependencies.authController,
        ),
        ChangeNotifierProvider<SettingsController>.value(
          value: dependencies.settingsController,
        ),
        ChangeNotifierProvider<InventoryController>.value(
          value: dependencies.inventoryController,
        ),
      ],
      child: Consumer2<SettingsController, AuthController>(
        builder: (
          BuildContext context,
          SettingsController settings,
          AuthController auth,
          Widget? _,
        ) {
          final Widget target = (requireAuth && !auth.isAuthenticated)
              ? const LoginPage(key: ValueKey<String>('auth_login'))
              : const _StockaHomeShell(key: ValueKey<String>('home_shell'));

          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.flutterThemeMode,
            home: AnimatedSwitcher(
              duration: animateEntrance
                  ? const Duration(milliseconds: 460)
                  : Duration.zero,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.98, end: 1.0)
                        .animate(animation),
                    child: child,
                  ),
                );
              },
              child: target,
            ),
          );
        },
      ),
    );
  }
}

class _StockaHomeShell extends StatefulWidget {
  const _StockaHomeShell({super.key});

  @override
  State<_StockaHomeShell> createState() => _StockaHomeShellState();
}

class _StockaHomeShellState extends State<_StockaHomeShell> {
  int _currentIndex = 0;

  void _onSelectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  Widget? _buildFab(BuildContext context) {
    final Widget? fab = switch (_currentIndex) {
      1 => FloatingActionButton.extended(
          key: const ValueKey<String>('fab_add_product'),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ProductFormPage(),
              ),
            );
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Product'),
        ),
      _ => null,
    };

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: fab ?? const SizedBox.shrink(key: ValueKey<String>('fab_none')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final InventoryController inventory = context.watch<InventoryController>();
    final int alertCount = inventory.summary.alertCount;

    final List<NavDestinationItem> destinations = <NavDestinationItem>[
      const NavDestinationItem(
        label: 'Home',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      const NavDestinationItem(
        label: 'Inventory',
        icon: Icons.inventory_2_outlined,
        selectedIcon: Icons.inventory_2_rounded,
      ),
      NavDestinationItem(
        label: 'Alerts',
        icon: Icons.notifications_outlined,
        selectedIcon: Icons.notifications_rounded,
        badgeCount: alertCount,
      ),
      const NavDestinationItem(
        label: 'Safety Guide',
        icon: Icons.health_and_safety_outlined,
        selectedIcon: Icons.health_and_safety_rounded,
      ),
      const NavDestinationItem(
        label: 'Profile',
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
      ),
    ];

    final Widget activePage = switch (_currentIndex) {
      0 => DashboardPage(
          key: const ValueKey<int>(0),
          onNavigateTab: _onSelectTab,
        ),
      1 => const ProductsPage(key: ValueKey<int>(1)),
      2 => const AlertsPage(key: ValueKey<int>(2)),
      3 => const SafetyGuidePage(key: ValueKey<int>(3)),
      _ => const ProfilePage(key: ValueKey<int>(4)),
    };

    return ResponsiveScaffold(
      currentIndex: _currentIndex,
      onDestinationSelected: _onSelectTab,
      destinations: destinations,
      floatingActionButton: _buildFab(context),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (Widget child, Animation<double> animation) {
          final Animation<Offset> slide = Tween<Offset>(
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
        child: activePage,
      ),
    );
  }
}
