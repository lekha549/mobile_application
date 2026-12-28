import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_enums.dart';
import '../../domain/entities/app_settings.dart';

class SettingsLocalDataSource {
  SettingsLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  Future<AppSettings> load() async {
    final String? raw = _prefs.getString(AppConstants.settingsStorageKey);
    if (raw == null || raw.isEmpty) {
      return const AppSettings();
    }
    try {
      final Map<String, dynamic> map =
          jsonDecode(raw) as Map<String, dynamic>;
      return AppSettings(
        businessName: (map['businessName'] as String?)?.trim().isNotEmpty == true
            ? map['businessName'] as String
            : 'Stocka Store',
        currencyCode: (map['currencyCode'] as String?) ?? 'USD',
        currencySymbol: (map['currencySymbol'] as String?) ?? '\$',
        defaultReorderPoint: (map['defaultReorderPoint'] as int?) ?? 5,
        themeMode: AppThemeMode.fromString(map['themeMode'] as String?),
        compactCards: (map['compactCards'] as bool?) ?? false,
      );
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> save(AppSettings settings) async {
    final Map<String, dynamic> map = <String, dynamic>{
      'businessName': settings.businessName,
      'currencyCode': settings.currencyCode,
      'currencySymbol': settings.currencySymbol,
      'defaultReorderPoint': settings.defaultReorderPoint,
      'themeMode': settings.themeMode.name,
      'compactCards': settings.compactCards,
    };
    await _prefs.setString(
      AppConstants.settingsStorageKey,
      jsonEncode(map),
    );
  }
}
