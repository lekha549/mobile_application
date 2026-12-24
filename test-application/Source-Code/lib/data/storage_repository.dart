import '../models/app_settings.dart';
import '../models/incident.dart';
import '../models/inventory_log_entry.dart';
import '../models/organization.dart';
import '../models/safety_guide.dart';
import '../models/supply_item.dart';
import '../models/user_account.dart';

/// Persistence contract allowing local storage and test fakes to swap cleanly.
abstract class StorageRepository {
  Future<List<SupplyItem>> loadItems();
  Future<void> saveItems(List<SupplyItem> items);

  Future<List<InventoryLogEntry>> loadLogs();
  Future<void> saveLogs(List<InventoryLogEntry> logs);

  Future<List<SafetyGuide>> loadGuides();
  Future<void> saveGuides(List<SafetyGuide> guides);

  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);

  Future<List<UserAccount>> loadAccounts();
  Future<void> saveAccounts(List<UserAccount> accounts);

  Future<String?> loadActiveUserId();
  Future<void> saveActiveUserId(String? userId);

  Future<List<Organization>> loadOrganizations();
  Future<void> saveOrganizations(List<Organization> organizations);

  Future<List<Incident>> loadIncidents();
  Future<void> saveIncidents(List<Incident> incidents);
}

/// Lightweight in-memory repository used in unit and widget tests.
class InMemoryStorageRepository implements StorageRepository {
  List<SupplyItem> _items = [];
  List<InventoryLogEntry> _logs = [];
  List<SafetyGuide> _guides = [];
  AppSettings _settings = const AppSettings();
  List<UserAccount> _accounts = [];
  String? _activeUserId;
  List<Organization> _organizations = [];
  List<Incident> _incidents = [];

  @override
  Future<List<SupplyItem>> loadItems() async => List.of(_items);

  @override
  Future<void> saveItems(List<SupplyItem> items) async {
    _items = List.of(items);
  }

  @override
  Future<List<InventoryLogEntry>> loadLogs() async => List.of(_logs);

  @override
  Future<void> saveLogs(List<InventoryLogEntry> logs) async {
    _logs = List.of(logs);
  }

  @override
  Future<List<SafetyGuide>> loadGuides() async => List.of(_guides);

  @override
  Future<void> saveGuides(List<SafetyGuide> guides) async {
    _guides = List.of(guides);
  }

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<List<UserAccount>> loadAccounts() async => List.of(_accounts);

  @override
  Future<void> saveAccounts(List<UserAccount> accounts) async {
    _accounts = List.of(accounts);
  }

  @override
  Future<String?> loadActiveUserId() async => _activeUserId;

  @override
  Future<void> saveActiveUserId(String? userId) async {
    _activeUserId = userId;
  }

  @override
  Future<List<Organization>> loadOrganizations() async =>
      List.of(_organizations);

  @override
  Future<void> saveOrganizations(List<Organization> organizations) async {
    _organizations = List.of(organizations);
  }

  @override
  Future<List<Incident>> loadIncidents() async => List.of(_incidents);

  @override
  Future<void> saveIncidents(List<Incident> incidents) async {
    _incidents = List.of(incidents);
  }
}
