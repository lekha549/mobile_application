import 'package:flutter/material.dart';

/// Persisted user preferences for Stocka.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.seeded = false,
    this.hasCompletedOnboarding = false,
  });

  final ThemeMode themeMode;
  final bool seeded;
  final bool hasCompletedOnboarding;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? seeded,
    bool? hasCompletedOnboarding,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      seeded: seeded ?? this.seeded,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'seeded': seeded,
      'hasCompletedOnboarding': hasCompletedOnboarding,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final mode = ThemeMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => ThemeMode.system,
    );
    return AppSettings(
      themeMode: mode,
      seeded: json['seeded'] == true,
      hasCompletedOnboarding: json['hasCompletedOnboarding'] == true,
    );
  }
}
