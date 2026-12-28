class AppConstants {
  AppConstants._();

  static const String appName = 'Stocka';
  static const String appTagline = 'Smart Inventory, Safe Communities';
  static const String appVersion = '1.0.0';
  static const String databaseName = 'stocka_inventory.db';
  static const int databaseVersion = 4;

  static const String webStorageKey = 'stocka_web_inventory_v1';
  static const String settingsStorageKey = 'stocka_app_settings_v1';
  static const String authUsersStorageKey = 'stocka_auth_users_v1';
  static const String authSessionStorageKey = 'stocka_auth_session_v1';
  static const String authRememberedEmailKey = 'stocka_auth_remembered_email_v1';

  static const List<String> defaultUnits = <String>[
    'pcs',
    'box',
    'pack',
    'kg',
    'g',
    'L',
    'mL',
    'm',
    'set',
    'pair',
    'roll',
    'unit',
  ];

  static const List<CurrencyOption> supportedCurrencies = <CurrencyOption>[
    CurrencyOption(code: 'USD', symbol: '\$', label: 'US Dollar'),
    CurrencyOption(code: 'INR', symbol: '₹', label: 'Indian Rupee'),
    CurrencyOption(code: 'EUR', symbol: '€', label: 'Euro'),
    CurrencyOption(code: 'GBP', symbol: '£', label: 'British Pound'),
    CurrencyOption(code: 'JPY', symbol: '¥', label: 'Japanese Yen'),
    CurrencyOption(code: 'AED', symbol: 'د.إ', label: 'UAE Dirham'),
    CurrencyOption(code: 'CAD', symbol: 'CA\$', label: 'Canadian Dollar'),
    CurrencyOption(code: 'AUD', symbol: 'A\$', label: 'Australian Dollar'),
  ];

  /// Warm artisanal palette harmonized with Espresso Brown & Sandalwood.
  static const List<int> categoryColorPalette = <int>[
    0xFF5C3A21, // Espresso Brown
    0xFFB08252, // Warm Sandalwood
    0xFF8D5B3C, // Terracotta Bronze
    0xFF2E6F40, // Forest Sage
    0xFF7A4E3B, // Cinnamon Bark
    0xFF9C6644, // Caramel Leather
    0xFF4A6B6B, // Dusty Slate Teal
    0xFFB46212, // Spiced Amber
    0xFF6B4C62, // Smoked Plum
    0xFF6B705C, // Olive Moss
  ];
}

class CurrencyOption {
  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.label,
  });

  final String code;
  final String symbol;
  final String label;
}
