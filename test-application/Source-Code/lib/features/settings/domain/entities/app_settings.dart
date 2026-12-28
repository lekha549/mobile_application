import '../../../../core/constants/app_enums.dart';

class AppSettings {
  const AppSettings({
    this.businessName = 'Stocka Store',
    this.currencyCode = 'USD',
    this.currencySymbol = '\$',
    this.defaultReorderPoint = 5,
    this.themeMode = AppThemeMode.system,
    this.compactCards = false,
  });

  final String businessName;
  final String currencyCode;
  final String currencySymbol;
  final int defaultReorderPoint;
  final AppThemeMode themeMode;
  final bool compactCards;

  AppSettings copyWith({
    String? businessName,
    String? currencyCode,
    String? currencySymbol,
    int? defaultReorderPoint,
    AppThemeMode? themeMode,
    bool? compactCards,
  }) {
    return AppSettings(
      businessName: businessName ?? this.businessName,
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      defaultReorderPoint: defaultReorderPoint ?? this.defaultReorderPoint,
      themeMode: themeMode ?? this.themeMode,
      compactCards: compactCards ?? this.compactCards,
    );
  }
}
