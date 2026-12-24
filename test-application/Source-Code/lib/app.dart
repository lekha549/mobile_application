import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/stocka_controller.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';

/// Root widget configuring Material 3 light/dark themes and initial routing.
class StockaApp extends StatelessWidget {
  const StockaApp({
    super.key,
    required this.controller,
  });

  final StockaController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final Widget activeScreen;
        if (!controller.hasCompletedOnboarding) {
          activeScreen = OnboardingScreen(
            key: const ValueKey('onboarding'),
            controller: controller,
          );
        } else if (!controller.isSignedIn) {
          activeScreen = AuthScreen(
            key: const ValueKey('auth'),
            controller: controller,
          );
        } else {
          activeScreen = HomeShell(
            key: const ValueKey('home'),
            controller: controller,
          );
        }

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: activeScreen,
          ),
        );
      },
    );
  }
}
