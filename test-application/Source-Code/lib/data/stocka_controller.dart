import 'package:flutter/material.dart';

import '../core/utils/password_hasher.dart';
import '../models/app_settings.dart';
import '../models/incident.dart';
import '../models/inventory_log_entry.dart';
import '../models/organization.dart';
import '../models/safety_guide.dart';
import '../models/supply_item.dart';
import '../models/user_account.dart';
import 'seed_data.dart';
import 'storage_repository.dart';

/// Central offline-first state controller for Stocka.
class StockaController extends ChangeNotifier {
  StockaController(this._repository);

  final StorageRepository _repository;

  bool _isInitialized = false;
  List<SupplyItem> _items = [];
  List<InventoryLogEntry> _logs = [];
  List<SafetyGuide> _guides = [];
  AppSettings _settings = const AppSettings();
  List<UserAccount> _accounts = [];
  String? _activeUserId;
  List<Organization> _organizations = [];
  List<Incident> _incidents = [];
  int _idCounter = 0;

  bool get isInitialized => _isInitialized;
  List<SupplyItem> get items => List.unmodifiable(_items);
  List<InventoryLogEntry> get logs => List.unmodifiable(_logs);
  List<SafetyGuide> get guides => List.unmodifiable(_guides);
  AppSettings get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;
  bool get hasCompletedOnboarding => _settings.hasCompletedOnboarding;
  List<UserAccount> get accounts => List.unmodifiable(_accounts);
  List<Organization> get organizations => List.unmodifiable(_organizations);
  List<Incident> get incidents => List.unmodifiable(_incidents);
  List<Incident> get activeIncidents =>
      _incidents.where((i) => i.status == IncidentStatus.active).toList();
  int get activeIncidentCount => activeIncidents.length;
  int get monitoringIncidentCount =>
      _incidents.where((i) => i.status == IncidentStatus.monitoring).length;
  bool get isSignedIn => currentUser != null;

  UserAccount? get currentUser {
    final activeId = _activeUserId;
    if (activeId == null) return null;
    for (final account in _accounts) {
      if (account.id == activeId) return account;
    }
    return null;
  }

  Organization? get currentOrganization {
    final user = currentUser;
    if (user == null) return null;
    if (user.organizationId.isNotEmpty) {
      for (final org in _organizations) {
        if (org.id == user.organizationId) return org;
      }
    }
    if (user.organizationName.trim().isNotEmpty) {
      final lower = user.organizationName.trim().toLowerCase();
      for (final org in _organizations) {
        if (org.name.trim().toLowerCase() == lower) return org;
      }
    }
    return null;
  }

  bool get hasDemoOrganization =>
      _organizations.any((o) => o.inviteCode == SeedData.demoInviteCode);

  List<UserAccount> membersForOrganization(String orgId) {
    final org = findOrganizationById(orgId);
    if (org == null) return const [];
    final memberSet = org.memberUserIds.toSet();
    return _accounts
        .where((a) => memberSet.contains(a.id) || a.organizationId == orgId)
        .toList();
  }

  Organization? findOrganizationById(String id) {
    for (final org in _organizations) {
      if (org.id == id) return org;
    }
    return null;
  }

  Organization? findOrganizationByInviteCode(String rawCode) {
    final normalized = InviteCodeGenerator.normalize(rawCode);
    if (normalized.isEmpty) return null;
    for (final org in _organizations) {
      if (InviteCodeGenerator.normalize(org.inviteCode) == normalized) {
        return org;
      }
    }
    return null;
  }

  bool canManageOrganization(Organization org) {
    final user = currentUser;
    if (user == null) return false;
    return org.createdByUserId == user.id ||
        user.role == UserRole.organization ||
        user.role == UserRole.coordinator;
  }

  int get totalUnits => _items.fold<int>(0, (sum, item) => sum + item.quantity);

  int countByStatus(StockStatus status, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    return _items.where((item) => item.statusAt(ref) == status).length;
  }

  int get okCount => countByStatus(StockStatus.ok);
  int get lowCount => countByStatus(StockStatus.low);
  int get outOfStockCount => countByStatus(StockStatus.outOfStock);
  int get expiringSoonCount => countByStatus(StockStatus.expiringSoon);
  int get expiredCount => countByStatus(StockStatus.expired);

  int get attentionCount =>
      lowCount + outOfStockCount + expiringSoonCount + expiredCount;

  int get readinessPercentage {
    if (_items.isEmpty) return 0;
    return ((okCount / _items.length) * 100).round();
  }

  /// Items needing attention, ordered from most critical to least critical.
  List<SupplyItem> get alertItems {
    final ref = DateTime.now();
    final flagged =
        _items.where((item) => item.statusAt(ref).needsAttention).toList();
    flagged.sort((a, b) {
      final rankCmp = a
          .statusAt(ref)
          .severityRank
          .compareTo(b.statusAt(ref).severityRank);
      if (rankCmp != 0) return rankCmp;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return flagged;
  }

  int get totalChecklistSteps =>
      _guides.fold<int>(0, (sum, g) => sum + g.steps.length);

  int get completedChecklistSteps =>
      _guides.fold<int>(0, (sum, g) => sum + g.completedStepsCount);

  List<SafetyGuide> guidesForPhase(GuidePhase phase) {
    return _guides.where((g) => g.phase == phase).toList();
  }

  SupplyItem? findItemById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  SafetyGuide? findGuideById(String id) {
    for (final guide in _guides) {
      if (guide.id == id) return guide;
    }
    return null;
  }

  List<InventoryLogEntry> logsForItem(String itemId) {
    return _logs.where((entry) => entry.itemId == itemId).toList();
  }

  /// Filters and sorts inventory records for search/category/status views.
  List<SupplyItem> filterItems({
    String query = '',
    SupplyCategory? category,
    StockStatus? status,
    bool attentionOnly = false,
    InventorySortOption sortBy = InventorySortOption.urgency,
  }) {
    final trimmed = query.trim().toLowerCase();
    final ref = DateTime.now();
    final matches = _items.where((item) {
      final itemStatus = item.statusAt(ref);
      if (category != null && item.category != category) return false;
      if (status != null && itemStatus != status) return false;
      if (attentionOnly && !itemStatus.needsAttention) return false;
      if (trimmed.isNotEmpty) {
        final hay = '${item.name} ${item.storage} ${item.location} '
                '${item.notes} ${item.category.label} ${itemStatus.label}'
            .toLowerCase();
        if (!hay.contains(trimmed)) return false;
      }
      return true;
    }).toList();

    matches.sort((a, b) {
      switch (sortBy) {
        case InventorySortOption.urgency:
          final statusCmp = a
              .statusAt(ref)
              .severityRank
              .compareTo(b.statusAt(ref).severityRank);
          if (statusCmp != 0) return statusCmp;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case InventorySortOption.nameAsc:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case InventorySortOption.quantityAsc:
          final qtyCmp = a.quantity.compareTo(b.quantity);
          if (qtyCmp != 0) return qtyCmp;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case InventorySortOption.quantityDesc:
          final qtyCmp = b.quantity.compareTo(a.quantity);
          if (qtyCmp != 0) return qtyCmp;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case InventorySortOption.expirySoonest:
          if (a.expiryDate == null && b.expiryDate == null) {
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          }
          if (a.expiryDate == null) return 1;
          if (b.expiryDate == null) return -1;
          final expCmp = a.expiryDate!.compareTo(b.expiryDate!);
          if (expCmp != 0) return expCmp;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case InventorySortOption.recentlyUpdated:
          final updCmp = b.updatedAt.compareTo(a.updatedAt);
          if (updCmp != 0) return updCmp;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
    });
    return matches;
  }

  Future<void> initialize({DateTime? now}) async {
    final settings = await _repository.loadSettings();
    final loadedItems = await _repository.loadItems();
    final loadedLogs = await _repository.loadLogs();
    final loadedGuides = await _repository.loadGuides();
    final loadedAccounts = await _repository.loadAccounts();
    final loadedActiveUserId = await _repository.loadActiveUserId();
    final loadedOrganizations = await _repository.loadOrganizations();
    final loadedIncidents = await _repository.loadIncidents();

    _accounts = loadedAccounts;
    _activeUserId = loadedAccounts.any((a) => a.id == loadedActiveUserId)
        ? loadedActiveUserId
        : null;
    _organizations = loadedOrganizations.isEmpty
        ? SeedData.starterOrganizations(now: now)
        : loadedOrganizations;
    if (loadedOrganizations.isEmpty) {
      await _repository.saveOrganizations(_organizations);
    }

    if (!settings.seeded &&
        loadedItems.isEmpty &&
        loadedLogs.isEmpty &&
        loadedGuides.isEmpty) {
      _items = SeedData.starterItems(now: now);
      _logs = SeedData.starterLogs(now: now);
      _guides = SeedData.starterGuides();
      _incidents = loadedIncidents.isEmpty
          ? SeedData.starterIncidents(now: now)
          : loadedIncidents;
      _settings = settings.copyWith(seeded: true);
      await _persistAll();
    } else {
      _items = loadedItems;
      _logs = loadedLogs..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _guides = loadedGuides.isEmpty ? SeedData.starterGuides() : loadedGuides;
      _incidents = loadedIncidents;
      _settings = settings;
    }

    _isInitialized = true;
    notifyListeners();
  }

  /// Creates a new offline-first account and signs the user in automatically.
  ///
  /// If [inviteCode] is provided, joins that organization. Otherwise, if
  /// [organizationName] is provided, creates or links the organization so an
  /// invitation code is immediately available to share.
  Future<AuthResult> signUp({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
    String organizationName = '',
    String inviteCode = '',
  }) async {
    final trimmedName = fullName.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedOrg = organizationName.trim();
    final normalizedCode = InviteCodeGenerator.normalize(inviteCode);

    if (trimmedName.isEmpty) {
      return const AuthResult.failure('Enter your full name.');
    }
    if (!_isValidEmail(normalizedEmail)) {
      return const AuthResult.failure('Enter a valid email address.');
    }
    if (password.length < 6) {
      return const AuthResult.failure(
        'Password must be at least 6 characters long.',
      );
    }

    Organization? invitedOrg;
    if (normalizedCode.isNotEmpty) {
      invitedOrg = findOrganizationByInviteCode(normalizedCode);
      if (invitedOrg == null) {
        return const AuthResult.failure(
          'No organization matches that invitation code.',
        );
      }
    }

    if (invitedOrg == null &&
        role.requiresOrganization &&
        trimmedOrg.isEmpty) {
      return AuthResult.failure(
        'Enter an organization name or an invitation code for ${role.label} '
        'accounts.',
      );
    }
    if (_accounts.any((a) => a.email == normalizedEmail)) {
      return const AuthResult.failure(
        'An account with this email already exists on this device.',
      );
    }

    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hashPassword(password, salt);
    final userId = _nextId('user');
    final now = DateTime.now();

    Organization? targetOrg = invitedOrg;
    if (targetOrg == null && trimmedOrg.isNotEmpty) {
      final existingIdx = _organizations.indexWhere(
        (o) => o.name.trim().toLowerCase() == trimmedOrg.toLowerCase(),
      );
      if (existingIdx != -1) {
        targetOrg = _organizations[existingIdx];
      } else {
        targetOrg = Organization(
          id: _nextId('org'),
          name: trimmedOrg,
          inviteCode: _generateUniqueInviteCode(),
          createdByUserId: userId,
          memberUserIds: [userId],
          createdAt: now,
        );
        _organizations = [..._organizations, targetOrg];
      }
    }

    if (targetOrg != null && !targetOrg.memberUserIds.contains(userId)) {
      final idx = _organizations.indexWhere((o) => o.id == targetOrg!.id);
      if (idx != -1) {
        final updatedOrg = targetOrg.copyWith(
          memberUserIds: [...targetOrg.memberUserIds, userId],
        );
        final nextOrgs = List<Organization>.of(_organizations);
        nextOrgs[idx] = updatedOrg;
        _organizations = nextOrgs;
        targetOrg = updatedOrg;
      }
    }

    final account = UserAccount(
      id: userId,
      fullName: trimmedName,
      email: normalizedEmail,
      role: role,
      organizationId: targetOrg?.id ?? '',
      organizationName: targetOrg?.name ?? trimmedOrg,
      passwordHash: hash,
      passwordSalt: salt,
      createdAt: now,
    );

    _accounts = [..._accounts, account];
    _activeUserId = account.id;
    await _repository.saveAccounts(_accounts);
    await _repository.saveActiveUserId(_activeUserId);
    await _repository.saveOrganizations(_organizations);
    notifyListeners();
    return AuthResult.success(account);
  }

  /// Creates a new organization with a unique invitation code and links the
  /// signed-in user as its creator and member.
  Future<OrganizationResult> createOrganization({
    required String name,
    String description = '',
  }) async {
    final user = currentUser;
    if (user == null) {
      return const OrganizationResult.failure('Sign in to create an organization.');
    }

    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return const OrganizationResult.failure('Enter an organization name.');
    }
    if (_organizations.any(
      (o) => o.name.trim().toLowerCase() == trimmedName.toLowerCase(),
    )) {
      return const OrganizationResult.failure(
        'An organization with this name already exists on this device.',
      );
    }

    final previousOrg = currentOrganization;
    if (previousOrg != null) {
      _removeMemberFromOrg(previousOrg.id, user.id);
    }

    final org = Organization(
      id: _nextId('org'),
      name: trimmedName,
      inviteCode: _generateUniqueInviteCode(),
      description: description.trim(),
      createdByUserId: user.id,
      memberUserIds: [user.id],
      createdAt: DateTime.now(),
    );

    _organizations = [org, ..._organizations];
    _updateAccountOrganization(user.id, org.id, org.name);
    await _persistAuthAndOrgs();
    notifyListeners();
    return OrganizationResult.success(org);
  }

  /// Joins an existing organization using its invitation code.
  Future<OrganizationResult> joinOrganizationByCode(String rawCode) async {
    final user = currentUser;
    if (user == null) {
      return const OrganizationResult.failure('Sign in to join an organization.');
    }

    final normalized = InviteCodeGenerator.normalize(rawCode);
    if (normalized.isEmpty) {
      return const OrganizationResult.failure('Enter an invitation code.');
    }

    final target = findOrganizationByInviteCode(normalized);
    if (target == null) {
      return const OrganizationResult.failure(
        'Invalid invitation code. Check the code and try again.',
      );
    }

    final previousOrg = currentOrganization;
    if (previousOrg != null && previousOrg.id != target.id) {
      _removeMemberFromOrg(previousOrg.id, user.id);
    }

    final idx = _organizations.indexWhere((o) => o.id == target.id);
    var updatedOrg = _organizations[idx];
    if (!updatedOrg.memberUserIds.contains(user.id)) {
      updatedOrg = updatedOrg.copyWith(
        memberUserIds: [...updatedOrg.memberUserIds, user.id],
      );
      final nextOrgs = List<Organization>.of(_organizations);
      nextOrgs[idx] = updatedOrg;
      _organizations = nextOrgs;
    }

    _updateAccountOrganization(user.id, updatedOrg.id, updatedOrg.name);
    await _persistAuthAndOrgs();
    notifyListeners();
    return OrganizationResult.success(updatedOrg);
  }

  /// Generates a fresh invitation code for the given organization.
  Future<OrganizationResult> regenerateInviteCode(String organizationId) async {
    final idx = _organizations.indexWhere((o) => o.id == organizationId);
    if (idx == -1) {
      return const OrganizationResult.failure('Organization not found.');
    }
    final org = _organizations[idx];
    if (!canManageOrganization(org)) {
      return const OrganizationResult.failure(
        'Only an organization owner or coordinator can regenerate the code.',
      );
    }

    final updatedOrg = org.copyWith(inviteCode: _generateUniqueInviteCode());
    final nextOrgs = List<Organization>.of(_organizations);
    nextOrgs[idx] = updatedOrg;
    _organizations = nextOrgs;
    await _repository.saveOrganizations(_organizations);
    notifyListeners();
    return OrganizationResult.success(updatedOrg);
  }

  /// Removes the signed-in user from their current organization.
  Future<void> leaveCurrentOrganization() async {
    final user = currentUser;
    if (user == null) return;

    final org = currentOrganization;
    if (org != null) {
      _removeMemberFromOrg(org.id, user.id);
    }
    _updateAccountOrganization(user.id, '', '');
    await _persistAuthAndOrgs();
    notifyListeners();
  }

  void _removeMemberFromOrg(String orgId, String userId) {
    final idx = _organizations.indexWhere((o) => o.id == orgId);
    if (idx == -1) return;
    final org = _organizations[idx];
    final nextMembers = org.memberUserIds.where((id) => id != userId).toList();
    final nextOrgs = List<Organization>.of(_organizations);
    nextOrgs[idx] = org.copyWith(memberUserIds: nextMembers);
    _organizations = nextOrgs;
  }

  void _updateAccountOrganization(
    String userId,
    String orgId,
    String orgName,
  ) {
    final idx = _accounts.indexWhere((a) => a.id == userId);
    if (idx == -1) return;
    final nextAccounts = List<UserAccount>.of(_accounts);
    nextAccounts[idx] = nextAccounts[idx].copyWith(
      organizationId: orgId,
      organizationName: orgName,
    );
    _accounts = nextAccounts;
  }

  String _generateUniqueInviteCode() {
    var code = InviteCodeGenerator.generate();
    while (_organizations.any(
      (o) => InviteCodeGenerator.normalize(o.inviteCode) == code,
    )) {
      code = InviteCodeGenerator.generate();
    }
    return code;
  }

  Future<void> _persistAuthAndOrgs() async {
    await _repository.saveAccounts(_accounts);
    await _repository.saveOrganizations(_organizations);
  }

  /// Authenticates an existing local account by email and password.
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!_isValidEmail(normalizedEmail)) {
      return const AuthResult.failure('Enter a valid email address.');
    }
    if (password.isEmpty) {
      return const AuthResult.failure('Enter your password.');
    }

    UserAccount? match;
    for (final account in _accounts) {
      if (account.email == normalizedEmail) {
        match = account;
        break;
      }
    }
    if (match == null) {
      return const AuthResult.failure(
        'No account found for that email on this device.',
      );
    }

    final verified = PasswordHasher.verifyPassword(
      password: password,
      salt: match.passwordSalt,
      expectedHash: match.passwordHash,
    );
    if (!verified) {
      return const AuthResult.failure('Incorrect password. Please try again.');
    }

    _activeUserId = match.id;
    await _repository.saveActiveUserId(_activeUserId);
    notifyListeners();
    return AuthResult.success(match);
  }

  /// Signs out the current user while keeping local accounts and supply data.
  Future<void> signOut() async {
    if (_activeUserId == null) return;
    _activeUserId = null;
    await _repository.saveActiveUserId(null);
    notifyListeners();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  Future<SupplyItem> addItem({
    required String name,
    required SupplyCategory category,
    required int quantity,
    required String unit,
    required int minThreshold,
    String storage = '',
    required String location,
    DateTime? expiryDate,
    String notes = '',
  }) async {
    final now = DateTime.now();
    final item = SupplyItem(
      id: _nextId('item'),
      name: name.trim(),
      category: category,
      quantity: quantity < 0 ? 0 : quantity,
      unit: unit.trim().isEmpty ? 'units' : unit.trim(),
      minThreshold: minThreshold < 0 ? 0 : minThreshold,
      storage: storage.trim(),
      location: location.trim(),
      expiryDate: expiryDate,
      notes: notes.trim(),
      updatedAt: now,
    );

    _items = [item, ..._items];
    _prependLog(
      item: item,
      action: LogActionType.added,
      delta: item.quantity,
      note: 'Added ${item.quantity} ${item.unit} to inventory.',
      timestamp: now,
    );
    await _persistInventory();
    notifyListeners();
    return item;
  }

  Future<void> updateItem(
    SupplyItem updated, {
    String? note,
    LogActionType? actionOverride,
    bool logChange = true,
  }) async {
    final index = _items.indexWhere((i) => i.id == updated.id);
    if (index == -1) return;

    final previous = _items[index];
    final now = DateTime.now();
    final normalized = updated.copyWith(
      name: updated.name.trim(),
      unit: updated.unit.trim().isEmpty ? 'units' : updated.unit.trim(),
      storage: updated.storage.trim(),
      location: updated.location.trim(),
      notes: updated.notes.trim(),
      quantity: updated.quantity < 0 ? 0 : updated.quantity,
      minThreshold: updated.minThreshold < 0 ? 0 : updated.minThreshold,
      updatedAt: now,
    );

    final nextItems = List<SupplyItem>.of(_items);
    nextItems[index] = normalized;
    _items = nextItems;

    if (logChange) {
      final delta = normalized.quantity - previous.quantity;
      final locationChanged =
          previous.storage.trim().toLowerCase() !=
                  normalized.storage.trim().toLowerCase() ||
              previous.location.trim().toLowerCase() !=
                  normalized.location.trim().toLowerCase();
      final action = actionOverride ?? LogActionType.edited;
      final trimmedNote = (note ?? '').trim();

      String defaultNote;
      if (action == LogActionType.received && delta > 0) {
        defaultNote = 'Received +$delta ${normalized.unit}.';
      } else if (action == LogActionType.used && delta < 0) {
        defaultNote = 'Used ${delta.abs()} ${normalized.unit}.';
      } else if (action == LogActionType.moved) {
        defaultNote = 'Moved all ${normalized.quantity} ${normalized.unit}.';
      } else if (delta != 0) {
        defaultNote =
            'Quantity updated from ${previous.quantity} to ${normalized.quantity} ${normalized.unit}.';
      } else if (locationChanged) {
        defaultNote = 'Updated storage/location details.';
      } else {
        defaultNote = 'Updated item details.';
      }

      _prependLog(
        item: normalized,
        action: action,
        delta: delta,
        note: trimmedNote.isEmpty ? defaultNote : trimmedNote,
        fromLocation: locationChanged ? previous.fullLocationLabel : '',
        toLocation: locationChanged ? normalized.fullLocationLabel : '',
        timestamp: now,
      );
    }
    await _persistInventory();
    notifyListeners();
  }

  Future<void> adjustQuantity(
    String itemId,
    int delta, {
    String? note,
  }) async {
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index == -1 || delta == 0) return;

    final current = _items[index];
    final nextQty = (current.quantity + delta).clamp(0, 1000000);
    final appliedDelta = nextQty - current.quantity;
    if (appliedDelta == 0) return;

    final now = DateTime.now();
    final updated = current.copyWith(quantity: nextQty, updatedAt: now);
    final nextItems = List<SupplyItem>.of(_items);
    nextItems[index] = updated;
    _items = nextItems;

    final action =
        appliedDelta > 0 ? LogActionType.restocked : LogActionType.used;
    final defaultNote = appliedDelta > 0
        ? 'Restocked +$appliedDelta ${current.unit}.'
        : 'Used $appliedDelta ${current.unit}.';

    _prependLog(
      item: updated,
      action: action,
      delta: appliedDelta,
      note: note ?? defaultNote,
      timestamp: now,
    );
    await _persistInventory();
    notifyListeners();
  }

  /// Records incoming supply quantity for an existing item.
  Future<SupplyItem?> receiveStock(
    String itemId,
    int quantity, {
    String? note,
  }) async {
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index == -1 || quantity <= 0) return null;

    final current = _items[index];
    final nextQty = (current.quantity + quantity).clamp(0, 1000000);
    final appliedDelta = nextQty - current.quantity;
    if (appliedDelta <= 0) return current;

    final now = DateTime.now();
    final updated = current.copyWith(quantity: nextQty, updatedAt: now);
    final nextItems = List<SupplyItem>.of(_items);
    nextItems[index] = updated;
    _items = nextItems;

    final trimmedNote = (note ?? '').trim();
    _prependLog(
      item: updated,
      action: LogActionType.received,
      delta: appliedDelta,
      note: trimmedNote.isEmpty
          ? 'Received +$appliedDelta ${current.unit}.'
          : trimmedNote,
      timestamp: now,
    );
    await _persistInventory();
    notifyListeners();
    return updated;
  }

  /// Records outgoing/used supply quantity for an existing item.
  Future<SupplyItem?> useStock(
    String itemId,
    int quantity, {
    String? note,
  }) async {
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index == -1 || quantity <= 0) return null;

    final current = _items[index];
    final nextQty = (current.quantity - quantity).clamp(0, 1000000);
    final appliedDelta = nextQty - current.quantity;
    if (appliedDelta == 0) return current;

    final now = DateTime.now();
    final updated = current.copyWith(quantity: nextQty, updatedAt: now);
    final nextItems = List<SupplyItem>.of(_items);
    nextItems[index] = updated;
    _items = nextItems;

    final trimmedNote = (note ?? '').trim();
    _prependLog(
      item: updated,
      action: LogActionType.used,
      delta: appliedDelta,
      note: trimmedNote.isEmpty
          ? 'Used ${appliedDelta.abs()} ${current.unit}.'
          : trimmedNote,
      timestamp: now,
    );
    await _persistInventory();
    notifyListeners();
    return updated;
  }

  /// Moves all or part of an inventory item to a new storage/location.
  ///
  /// When moving the full quantity (or when the item currently has 0 units),
  /// the record is relocated in place and its current quantity is preserved.
  /// When moving a partial quantity, the source quantity decreases by
  /// [moveQuantity], and if [transferToDestination] is true the moved units are
  /// merged into a matching record at the destination or added as a new record.
  Future<MoveItemResult> moveItem(
    String itemId, {
    required String newStorage,
    required String newLocation,
    int? moveQuantity,
    String? note,
    bool transferToDestination = true,
  }) async {
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index == -1) {
      return const MoveItemResult.failure('Supply item not found.');
    }

    final current = _items[index];
    final targetStorage = newStorage.trim();
    final targetLocation = newLocation.trim();
    if (targetStorage.isEmpty && targetLocation.isEmpty) {
      return const MoveItemResult.failure(
        'Enter a destination storage or location.',
      );
    }

    final sameStorage =
        targetStorage.toLowerCase() == current.storage.trim().toLowerCase();
    final sameLocation =
        targetLocation.toLowerCase() == current.location.trim().toLowerCase();
    if (sameStorage && sameLocation) {
      return const MoveItemResult.failure(
        'Choose a different storage or location from the current one.',
      );
    }

    final requestedQty = moveQuantity ?? current.quantity;
    if (current.quantity > 0 && requestedQty <= 0) {
      return const MoveItemResult.failure(
        'Quantity to move must be greater than zero.',
      );
    }
    if (current.quantity > 0 && requestedQty > current.quantity) {
      return MoveItemResult.failure(
        'Cannot move more than ${current.quantity} ${current.unit} on hand.',
      );
    }

    final now = DateTime.now();
    final fromLabel = current.fullLocationLabel;
    final toParts = <String>[
      if (targetStorage.isNotEmpty) targetStorage,
      if (targetLocation.isNotEmpty) targetLocation,
    ];
    final toLabel = toParts.join(' • ');
    final trimmedNote = (note ?? '').trim();
    final isFullMove = current.quantity == 0 || requestedQty == current.quantity;

    if (isFullMove) {
      final updated = current.copyWith(
        storage: targetStorage,
        location: targetLocation,
        updatedAt: now,
      );
      final nextItems = List<SupplyItem>.of(_items);
      nextItems[index] = updated;
      _items = nextItems;

      _prependLog(
        item: updated,
        action: LogActionType.moved,
        delta: 0,
        note: trimmedNote.isEmpty
            ? 'Moved all ${current.quantity} ${current.unit}.'
            : trimmedNote,
        fromLocation: fromLabel,
        toLocation: toLabel,
        timestamp: now,
      );
      await _persistInventory();
      notifyListeners();
      return MoveItemResult.success(
        sourceItem: updated,
        movedQuantity: current.quantity,
        relocatedInPlace: true,
      );
    }

    final remainingQty = current.quantity - requestedQty;
    final updatedSource = current.copyWith(
      quantity: remainingQty,
      updatedAt: now,
    );
    final nextItems = List<SupplyItem>.of(_items);
    nextItems[index] = updatedSource;

    SupplyItem? destinationItem;
    if (transferToDestination) {
      final matchIndex = nextItems.indexWhere(
        (candidate) =>
            candidate.id != current.id &&
            candidate.name.trim().toLowerCase() ==
                current.name.trim().toLowerCase() &&
            candidate.category == current.category &&
            candidate.unit.trim().toLowerCase() ==
                current.unit.trim().toLowerCase() &&
            candidate.storage.trim().toLowerCase() ==
                targetStorage.toLowerCase() &&
            candidate.location.trim().toLowerCase() ==
                targetLocation.toLowerCase(),
      );

      if (matchIndex != -1) {
        final existingDest = nextItems[matchIndex];
        destinationItem = existingDest.copyWith(
          quantity: (existingDest.quantity + requestedQty).clamp(0, 1000000),
          updatedAt: now,
        );
        nextItems[matchIndex] = destinationItem;
      } else {
        destinationItem = SupplyItem(
          id: _nextId('item'),
          name: current.name,
          category: current.category,
          quantity: requestedQty,
          unit: current.unit,
          minThreshold: current.minThreshold,
          storage: targetStorage,
          location: targetLocation,
          expiryDate: current.expiryDate,
          notes: current.notes,
          updatedAt: now,
        );
        nextItems.insert(0, destinationItem);
      }
    }

    _items = nextItems;

    // Log destination receipt first so the source item's entry stays at the top.
    if (destinationItem != null) {
      _prependLog(
        item: destinationItem,
        action: LogActionType.moved,
        delta: requestedQty,
        note: trimmedNote.isEmpty
            ? 'Received $requestedQty ${current.unit} moved from $fromLabel.'
            : trimmedNote,
        fromLocation: fromLabel,
        toLocation: toLabel,
        timestamp: now,
      );
    }

    _prependLog(
      item: updatedSource,
      action: LogActionType.moved,
      delta: -requestedQty,
      note: trimmedNote.isEmpty
          ? 'Moved $requestedQty ${current.unit} to $toLabel.'
          : trimmedNote,
      fromLocation: fromLabel,
      toLocation: toLabel,
      timestamp: now,
    );

    await _persistInventory();
    notifyListeners();
    return MoveItemResult.success(
      sourceItem: updatedSource,
      destinationItem: destinationItem,
      movedQuantity: requestedQty,
      relocatedInPlace: false,
    );
  }

  Future<void> deleteItem(String itemId) async {
    final existing = findItemById(itemId);
    if (existing == null) return;

    final now = DateTime.now();
    _items = _items.where((i) => i.id != itemId).toList();
    _prependLog(
      item: existing,
      action: LogActionType.removed,
      delta: -existing.quantity,
      note: 'Removed record (${existing.quantity} ${existing.unit}).',
      timestamp: now,
    );
    await _persistInventory();
    notifyListeners();
  }

  Future<void> toggleChecklistStep(String guideId, String stepId) async {
    final gIndex = _guides.indexWhere((g) => g.id == guideId);
    if (gIndex == -1) return;

    final guide = _guides[gIndex];
    final updatedSteps = guide.steps.map((step) {
      if (step.id == stepId) {
        return step.copyWith(isDone: !step.isDone);
      }
      return step;
    }).toList();

    final nextGuides = List<SafetyGuide>.of(_guides);
    nextGuides[gIndex] = guide.copyWith(steps: updatedSteps);
    _guides = nextGuides;
    await _repository.saveGuides(_guides);
    notifyListeners();
  }

  Future<void> resetChecklist(String guideId) async {
    final gIndex = _guides.indexWhere((g) => g.id == guideId);
    if (gIndex == -1) return;

    final guide = _guides[gIndex];
    final updatedSteps =
        guide.steps.map((step) => step.copyWith(isDone: false)).toList();

    final nextGuides = List<SafetyGuide>.of(_guides);
    nextGuides[gIndex] = guide.copyWith(steps: updatedSteps);
    _guides = nextGuides;
    await _repository.saveGuides(_guides);
    notifyListeners();
  }

  Future<void> resetAllChecklists() async {
    _guides = _guides
        .map(
          (g) => g.copyWith(
            steps: g.steps.map((s) => s.copyWith(isDone: false)).toList(),
          ),
        )
        .toList();
    await _repository.saveGuides(_guides);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_settings.themeMode == mode) return;
    _settings = _settings.copyWith(themeMode: mode);
    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    if (_settings.hasCompletedOnboarding) return;
    _settings = _settings.copyWith(hasCompletedOnboarding: true);
    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> reopenOnboarding() async {
    if (!_settings.hasCompletedOnboarding) return;
    _settings = _settings.copyWith(hasCompletedOnboarding: false);
    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  Future<Incident> addIncident({
    required String title,
    required String location,
    required IncidentSeverity severity,
    String notes = '',
    IncidentStatus status = IncidentStatus.active,
  }) async {
    final now = DateTime.now();
    final incident = Incident(
      id: _nextId('inc'),
      title: title.trim(),
      location: location.trim(),
      severity: severity,
      status: status,
      notes: notes.trim(),
      startedAt: now,
      resolvedAt: status == IncidentStatus.resolved ? now : null,
    );
    _incidents = [incident, ..._incidents];
    await _repository.saveIncidents(_incidents);
    notifyListeners();
    return incident;
  }

  Future<void> updateIncidentStatus(
    String incidentId,
    IncidentStatus status,
  ) async {
    final idx = _incidents.indexWhere((i) => i.id == incidentId);
    if (idx == -1) return;

    final now = DateTime.now();
    final next = List<Incident>.of(_incidents);
    next[idx] = next[idx].copyWith(
      status: status,
      resolvedAt: status == IncidentStatus.resolved ? now : null,
      clearResolvedAt: status != IncidentStatus.resolved,
    );
    _incidents = next;
    await _repository.saveIncidents(_incidents);
    notifyListeners();
  }

  Future<void> deleteIncident(String incidentId) async {
    _incidents = _incidents.where((i) => i.id != incidentId).toList();
    await _repository.saveIncidents(_incidents);
    notifyListeners();
  }

  Future<void> resetToSampleData({DateTime? now}) async {
    _items = SeedData.starterItems(now: now);
    _logs = SeedData.starterLogs(now: now);
    _guides = SeedData.starterGuides();
    _incidents = SeedData.starterIncidents(now: now);
    _settings = _settings.copyWith(seeded: true);
    await _persistAll();
    notifyListeners();
  }

  void _prependLog({
    required SupplyItem item,
    required LogActionType action,
    required int delta,
    required String note,
    required DateTime timestamp,
    String fromLocation = '',
    String toLocation = '',
  }) {
    final user = currentUser;
    final entry = InventoryLogEntry(
      id: _nextId('log'),
      itemId: item.id,
      itemName: item.name,
      action: action,
      delta: delta,
      resultingQuantity: item.quantity,
      note: note,
      timestamp: timestamp,
      actorName: user?.fullName ?? '',
      actorRole: user?.role.shortLabel ?? '',
      fromLocation: fromLocation,
      toLocation: toLocation,
    );
    _logs = [entry, ..._logs];
  }

  String _nextId(String prefix) {
    _idCounter++;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  Future<void> _persistInventory() async {
    await _repository.saveItems(_items);
    await _repository.saveLogs(_logs);
  }

  Future<void> _persistAll() async {
    await _repository.saveItems(_items);
    await _repository.saveLogs(_logs);
    await _repository.saveGuides(_guides);
    await _repository.saveIncidents(_incidents);
    await _repository.saveSettings(_settings);
  }
}

/// Outcome of a full or partial stock move operation.
class MoveItemResult {
  const MoveItemResult.success({
    required this.sourceItem,
    required this.movedQuantity,
    required this.relocatedInPlace,
    this.destinationItem,
  })  : isSuccess = true,
        errorMessage = null;

  const MoveItemResult.failure(String message)
      : isSuccess = false,
        errorMessage = message,
        sourceItem = null,
        destinationItem = null,
        movedQuantity = 0,
        relocatedInPlace = false;

  final bool isSuccess;
  final String? errorMessage;
  final SupplyItem? sourceItem;
  final SupplyItem? destinationItem;
  final int movedQuantity;
  final bool relocatedInPlace;
}
