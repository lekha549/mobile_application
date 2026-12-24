import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../models/app_settings.dart';
import '../models/incident.dart';
import '../models/inventory_log_entry.dart';
import '../models/organization.dart';
import '../models/safety_guide.dart';
import '../models/supply_item.dart';
import '../models/user_account.dart';
import 'storage_repository.dart';

/// Offline-first JSON persistence backed by SharedPreferences (Android & Web).
class LocalStorageRepository implements StorageRepository {
  LocalStorageRepository(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorageRepository> create() async {
    final prefs = await SharedPreferences.getInstance();
    final repo = LocalStorageRepository(prefs);
    await prefs.setInt(
      AppConstants.storageSchemaKey,
      AppConstants.schemaVersion,
    );
    return repo;
  }

  @override
  Future<List<SupplyItem>> loadItems() async {
    final raw = _prefs.getString(AppConstants.storageItemsKey);
    if (raw == null || raw.isEmpty) return [];
    return _decodeList(raw, SupplyItem.fromJson);
  }

  @override
  Future<void> saveItems(List<SupplyItem> items) async {
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await _prefs.setString(AppConstants.storageItemsKey, encoded);
  }

  @override
  Future<List<InventoryLogEntry>> loadLogs() async {
    final raw = _prefs.getString(AppConstants.storageLogsKey);
    if (raw == null || raw.isEmpty) return [];
    return _decodeList(raw, InventoryLogEntry.fromJson);
  }

  @override
  Future<void> saveLogs(List<InventoryLogEntry> logs) async {
    final encoded = jsonEncode(logs.map((entry) => entry.toJson()).toList());
    await _prefs.setString(AppConstants.storageLogsKey, encoded);
  }

  @override
  Future<List<SafetyGuide>> loadGuides() async {
    final raw = _prefs.getString(AppConstants.storageGuidesKey);
    if (raw == null || raw.isEmpty) return [];
    return _decodeList(raw, SafetyGuide.fromJson);
  }

  @override
  Future<void> saveGuides(List<SafetyGuide> guides) async {
    final encoded = jsonEncode(guides.map((guide) => guide.toJson()).toList());
    await _prefs.setString(AppConstants.storageGuidesKey, encoded);
  }

  @override
  Future<AppSettings> loadSettings() async {
    final raw = _prefs.getString(AppConstants.storageSettingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
    } catch (_) {
      return const AppSettings();
    }
    return const AppSettings();
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(
      AppConstants.storageSettingsKey,
      jsonEncode(settings.toJson()),
    );
  }

  @override
  Future<List<UserAccount>> loadAccounts() async {
    final raw = _prefs.getString(AppConstants.storageAccountsKey);
    if (raw == null || raw.isEmpty) return [];
    return _decodeList(raw, UserAccount.fromJson);
  }

  @override
  Future<void> saveAccounts(List<UserAccount> accounts) async {
    final encoded =
        jsonEncode(accounts.map((account) => account.toJson()).toList());
    await _prefs.setString(AppConstants.storageAccountsKey, encoded);
  }

  @override
  Future<String?> loadActiveUserId() async {
    final value = _prefs.getString(AppConstants.storageActiveUserIdKey);
    if (value == null || value.isEmpty) return null;
    return value;
  }

  @override
  Future<void> saveActiveUserId(String? userId) async {
    if (userId == null || userId.isEmpty) {
      await _prefs.remove(AppConstants.storageActiveUserIdKey);
    } else {
      await _prefs.setString(AppConstants.storageActiveUserIdKey, userId);
    }
  }

  @override
  Future<List<Organization>> loadOrganizations() async {
    final raw = _prefs.getString(AppConstants.storageOrganizationsKey);
    if (raw == null || raw.isEmpty) return [];
    return _decodeList(raw, Organization.fromJson);
  }

  @override
  Future<void> saveOrganizations(List<Organization> organizations) async {
    final encoded =
        jsonEncode(organizations.map((org) => org.toJson()).toList());
    await _prefs.setString(AppConstants.storageOrganizationsKey, encoded);
  }

  @override
  Future<List<Incident>> loadIncidents() async {
    final raw = _prefs.getString(AppConstants.storageIncidentsKey);
    if (raw == null || raw.isEmpty) return [];
    return _decodeList(raw, Incident.fromJson);
  }

  @override
  Future<void> saveIncidents(List<Incident> incidents) async {
    final encoded = jsonEncode(incidents.map((i) => i.toJson()).toList());
    await _prefs.setString(AppConstants.storageIncidentsKey, encoded);
  }

  List<T> _decodeList<T>(
    String raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
