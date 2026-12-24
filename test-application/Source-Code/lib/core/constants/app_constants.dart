/// Application-wide constants for Stocka.
class AppConstants {
  AppConstants._();

  static const String appName = 'Stocka';
  static const String appTagline =
      'Community supply readiness & incident response guidance';
  static const String appVersion = '1.0.0';
  static const int schemaVersion = 1;

  /// Items expiring within this window are flagged as expiring soon.
  static const int expiringSoonDays = 30;

  /// Storage keys used by LocalStorageRepository.
  static const String storageItemsKey = 'stocka.v1.items';
  static const String storageLogsKey = 'stocka.v1.logs';
  static const String storageGuidesKey = 'stocka.v1.guides';
  static const String storageSettingsKey = 'stocka.v1.settings';
  static const String storageAccountsKey = 'stocka.v1.accounts';
  static const String storageActiveUserIdKey = 'stocka.v1.active_user_id';
  static const String storageOrganizationsKey = 'stocka.v1.organizations';
  static const String storageIncidentsKey = 'stocka.v1.incidents';
  static const String storageSchemaKey = 'stocka.v1.schema_version';

  /// Common units offered as quick-select chips in the item form.
  static const List<String> commonUnits = [
    'bottles',
    'liters',
    'cans',
    'packs',
    'boxes',
    'tablets',
    'kits',
    'blankets',
    'units',
    'rolls',
    'pairs',
    'sets',
  ];

  /// Common storage container types offered as quick-select chips.
  static const List<String> commonStorageTypes = [
    'Shelf',
    'Cabinet',
    'Rack',
    'Blue Tote',
    'Bin',
    'Crate',
    'Drawer',
    'Cold Box',
  ];
}
