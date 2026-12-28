import 'package:flutter/material.dart';

import '../../../../core/constants/app_enums.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._repository);

  final SettingsRepository _repository;

  AppSettings _settings = const AppSettings();
  bool _loaded = false;

  AppSettings get settings => _settings;
  bool get isLoaded => _loaded;
  String get currencySymbol => _settings.currencySymbol;

  ThemeMode get flutterThemeMode {
    switch (_settings.themeMode) {
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  Future<void> load() async {
    _settings = await _repository.loadSettings();
    _loaded = true;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _repository.saveSettings(updated);
  }

  Future<void> setThemeMode(AppThemeMode mode) {
    return updateSettings(_settings.copyWith(themeMode: mode));
  }

  Future<void> setCurrency({required String code, required String symbol}) {
    return updateSettings(
      _settings.copyWith(currencyCode: code, currencySymbol: symbol),
    );
  }

  Future<void> setBusinessName(String name) {
    final String trimmed = name.trim();
    return updateSettings(
      _settings.copyWith(
        businessName: trimmed.isEmpty ? 'Stocka Store' : trimmed,
      ),
    );
  }

  Future<void> setDefaultReorderPoint(int value) {
    return updateSettings(
      _settings.copyWith(defaultReorderPoint: value < 0 ? 0 : value),
    );
  }

  Future<void> setCompactCards(bool value) {
    return updateSettings(_settings.copyWith(compactCards: value));
  }
}
