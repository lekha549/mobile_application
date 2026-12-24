import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocka/data/seed_data.dart';
import 'package:stocka/data/stocka_controller.dart';
import 'package:stocka/data/storage_repository.dart';
import 'package:stocka/models/incident.dart';
import 'package:stocka/models/inventory_log_entry.dart';
import 'package:stocka/models/supply_item.dart';
import 'package:stocka/models/user_account.dart';

void main() {
  late InMemoryStorageRepository repo;
  late StockaController controller;

  setUp(() async {
    repo = InMemoryStorageRepository();
    controller = StockaController(repo);
    await controller.initialize(now: DateTime(2026, 6, 15));
  });

  test('initializes with starter community data once', () async {
    expect(controller.isInitialized, isTrue);
    expect(controller.items, isNotEmpty);
    expect(controller.guides, isNotEmpty);
    expect(controller.settings.seeded, isTrue);

    final persistedItems = await repo.loadItems();
    expect(persistedItems.length, controller.items.length);
  });

  test('add, adjust, edit, and delete record activity log entries', () async {
    final initialLogCount = controller.logs.length;

    final added = await controller.addItem(
      name: 'Portable Radio',
      category: SupplyCategory.powerLight,
      quantity: 2,
      unit: 'units',
      minThreshold: 2,
      storage: 'Blue Tote',
      location: 'Command Center',
      notes: 'Includes spare antenna',
    );
    expect(controller.findItemById(added.id), isNotNull);
    expect(controller.findItemById(added.id)!.storage, 'Blue Tote');
    expect(controller.logs.first.action, LogActionType.added);

    await controller.adjustQuantity(added.id, 3);
    expect(controller.findItemById(added.id)!.quantity, 5);
    expect(controller.logs.first.action, LogActionType.restocked);
    expect(controller.logs.first.delta, 3);

    await controller.adjustQuantity(added.id, -2);
    expect(controller.findItemById(added.id)!.quantity, 3);
    expect(controller.logs.first.action, LogActionType.used);
    expect(controller.logs.first.delta, -2);

    await controller.updateItem(
      controller.findItemById(added.id)!.copyWith(location: 'Shelf B'),
    );
    expect(controller.findItemById(added.id)!.location, 'Shelf B');
    expect(controller.logs.first.action, LogActionType.edited);

    await controller.deleteItem(added.id);
    expect(controller.findItemById(added.id), isNull);
    expect(controller.logs.first.action, LogActionType.removed);
    expect(controller.logs.length, initialLogCount + 5);
  });

  test('clamps quantity to zero when decrementing below zero', () async {
    final added = await controller.addItem(
      name: 'Blankets',
      category: SupplyCategory.other,
      quantity: 1,
      unit: 'units',
      minThreshold: 2,
      location: 'Hall Closet',
    );

    await controller.adjustQuantity(added.id, -10);
    expect(controller.findItemById(added.id)!.quantity, 0);
  });

  test('filters items by query, category, and attention state', () {
    final waterOnly = controller.filterItems(category: SupplyCategory.water);
    expect(waterOnly, isNotEmpty);
    expect(waterOnly.every((i) => i.category == SupplyCategory.water), isTrue);

    final medicineOnly =
        controller.filterItems(category: SupplyCategory.medicine);
    expect(medicineOnly, isNotEmpty);
    expect(
      medicineOnly.every((i) => i.category == SupplyCategory.medicine),
      isTrue,
    );

    final shelterOnly =
        controller.filterItems(category: SupplyCategory.shelter);
    expect(shelterOnly, isNotEmpty);
    expect(
      shelterOnly.every((i) => i.category == SupplyCategory.shelter),
      isTrue,
    );

    final equipmentOnly =
        controller.filterItems(category: SupplyCategory.equipment);
    expect(equipmentOnly, isNotEmpty);
    expect(
      equipmentOnly.every((i) => i.category == SupplyCategory.equipment),
      isTrue,
    );

    final batterySearch = controller.filterItems(query: 'aa alkaline');
    expect(batterySearch.length, 1);
    expect(batterySearch.first.name, contains('Batteries'));

    // Notes are searchable too (LED Flashlights mentions spare batteries).
    final noteSearch = controller.filterItems(query: 'batteries');
    expect(noteSearch.length, 2);

    final attention = controller.filterItems(attentionOnly: true);
    expect(attention, isNotEmpty);
    expect(attention.every((i) => i.status.needsAttention), isTrue);

    final outOfStock =
        controller.filterItems(status: StockStatus.outOfStock);
    expect(outOfStock, isNotEmpty);
    expect(outOfStock.every((i) => i.quantity == 0), isTrue);

    final byName = controller.filterItems(sortBy: InventorySortOption.nameAsc);
    expect(
      byName.first.name.compareTo(byName.last.name) <= 0,
      isTrue,
    );

    final byQtyLow =
        controller.filterItems(sortBy: InventorySortOption.quantityAsc);
    expect(byQtyLow.first.quantity <= byQtyLow.last.quantity, isTrue);

    final byQtyHigh =
        controller.filterItems(sortBy: InventorySortOption.quantityDesc);
    expect(byQtyHigh.first.quantity >= byQtyHigh.last.quantity, isTrue);
  });

  test('toggles and resets safety checklist steps', () async {
    final guide = controller.guides.first;
    final step = guide.steps.first;
    final wasDone = step.isDone;

    await controller.toggleChecklistStep(guide.id, step.id);
    expect(
      controller.findGuideById(guide.id)!.steps.first.isDone,
      !wasDone,
    );

    await controller.resetChecklist(guide.id);
    expect(controller.findGuideById(guide.id)!.completedStepsCount, 0);
  });

  test('persists theme mode preference', () async {
    await controller.setThemeMode(ThemeMode.dark);
    expect(controller.themeMode, ThemeMode.dark);
    final saved = await repo.loadSettings();
    expect(saved.themeMode, ThemeMode.dark);
  });

  test('completes and reopens onboarding with persistence', () async {
    expect(controller.hasCompletedOnboarding, isFalse);

    await controller.completeOnboarding();
    expect(controller.hasCompletedOnboarding, isTrue);
    expect((await repo.loadSettings()).hasCompletedOnboarding, isTrue);

    await controller.reopenOnboarding();
    expect(controller.hasCompletedOnboarding, isFalse);
    expect((await repo.loadSettings()).hasCompletedOnboarding, isFalse);
  });

  group('account creation and sign-in', () {
    test('supports member, organization, and coordinator roles', () async {
      final memberResult = await controller.signUp(
        fullName: 'Sam Rivera',
        email: 'sam@example.org',
        password: 'password123',
        role: UserRole.member,
      );
      expect(memberResult.isSuccess, isTrue);
      expect(controller.currentUser?.role, UserRole.member);
      expect(controller.isSignedIn, isTrue);

      await controller.signOut();
      expect(controller.isSignedIn, isFalse);

      final orgMissing = await controller.signUp(
        fullName: 'Jordan Lee',
        email: 'hub@example.org',
        password: 'password123',
        role: UserRole.organization,
      );
      expect(orgMissing.isSuccess, isFalse);

      final orgResult = await controller.signUp(
        fullName: 'Jordan Lee',
        email: 'hub@example.org',
        password: 'password123',
        role: UserRole.organization,
        organizationName: 'Riverbend Aid',
      );
      expect(orgResult.isSuccess, isTrue);
      expect(controller.currentUser?.organizationName, 'Riverbend Aid');

      final duplicate = await controller.signUp(
        fullName: 'Duplicate User',
        email: 'HUB@example.org',
        password: 'password123',
        role: UserRole.coordinator,
        organizationName: 'Riverbend Aid',
      );
      expect(duplicate.isSuccess, isFalse);

      final stored = await repo.loadAccounts();
      expect(stored.length, 2);
      expect(
        stored.every((a) => a.passwordHash != 'password123'),
        isTrue,
      );
    });

    test('authenticates credentials and attributes inventory logs', () async {
      await controller.signUp(
        fullName: 'Maya Lin',
        email: 'maya@example.org',
        password: 'secretPassword',
        role: UserRole.coordinator,
        organizationName: 'Northside Emergency Team',
      );

      await controller.addItem(
        name: 'Thermal Blankets',
        category: SupplyCategory.other,
        quantity: 12,
        unit: 'units',
        minThreshold: 5,
        location: 'Shelf C',
      );
      expect(controller.logs.first.actorName, 'Maya Lin');
      expect(controller.logs.first.actorRole, 'Coordinator');

      await controller.signOut();
      final badLogin = await controller.signIn(
        email: 'maya@example.org',
        password: 'wrongPassword',
      );
      expect(badLogin.isSuccess, isFalse);
      expect(controller.isSignedIn, isFalse);

      final unknownLogin = await controller.signIn(
        email: 'nobody@example.org',
        password: 'secretPassword',
      );
      expect(unknownLogin.isSuccess, isFalse);

      final goodLogin = await controller.signIn(
        email: 'MAYA@example.org',
        password: 'secretPassword',
      );
      expect(goodLogin.isSuccess, isTrue);
      expect(controller.currentUser?.fullName, 'Maya Lin');
    });
  });

  group('organizations and invitation codes', () {
    test('creates org, joins with code, regenerates, and leaves', () async {
      await controller.signUp(
        fullName: 'Maya Lin',
        email: 'maya@example.org',
        password: 'password123',
        role: UserRole.member,
      );
      expect(controller.currentOrganization, isNull);

      final created = await controller.createOrganization(
        name: 'Harborview Relief',
        description: 'Coastal community hub',
      );
      expect(created.isSuccess, isTrue);
      final initialCode = created.organization!.inviteCode;
      expect(controller.currentOrganization?.name, 'Harborview Relief');
      expect(controller.currentUser?.organizationName, 'Harborview Relief');

      final rotated =
          await controller.regenerateInviteCode(created.organization!.id);
      expect(rotated.isSuccess, isTrue);
      expect(rotated.organization!.inviteCode, isNot(initialCode));

      await controller.signOut();
      final joinedAtSignUp = await controller.signUp(
        fullName: 'Sam Rivera',
        email: 'sam@example.org',
        password: 'password123',
        role: UserRole.member,
        inviteCode: '  ${rotated.organization!.inviteCode.toLowerCase()} ',
      );
      expect(joinedAtSignUp.isSuccess, isTrue);
      expect(controller.currentOrganization?.id, created.organization!.id);
      expect(
        controller.membersForOrganization(created.organization!.id).length,
        2,
      );

      final badJoin = await controller.joinOrganizationByCode('WRONG-CODE');
      expect(badJoin.isSuccess, isFalse);

      final demoJoin =
          await controller.joinOrganizationByCode(SeedData.demoInviteCode);
      expect(demoJoin.isSuccess, isTrue);
      expect(
        controller.currentOrganization?.name,
        'Oakridge Community Relief',
      );

      await controller.leaveCurrentOrganization();
      expect(controller.currentOrganization, isNull);
      expect(controller.currentUser?.organizationName, isEmpty);
    });
  });

  group('incidents management', () {
    test('seeds starter incidents, creates, resolves, and deletes', () async {
      final initialCount = controller.incidents.length;
      final initialActive = controller.activeIncidentCount;
      expect(initialActive, 1);

      final created = await controller.addIncident(
        title: 'Water Main Break',
        location: 'Sector B',
        severity: IncidentSeverity.critical,
        notes: 'Distribute bottled reserves',
      );
      expect(controller.activeIncidentCount, initialActive + 1);

      await controller.updateIncidentStatus(
        created.id,
        IncidentStatus.resolved,
      );
      expect(controller.activeIncidentCount, initialActive);
      expect(
        controller.incidents.firstWhere((i) => i.id == created.id).resolvedAt,
        isNotNull,
      );

      await controller.deleteIncident(created.id);
      expect(controller.incidents.length, initialCount);
    });
  });

  group('receive, use, and move stock operations', () {
    test('receiveStock and useStock update quantity and log entries', () async {
      final item = await controller.addItem(
        name: 'Bottled Water',
        category: SupplyCategory.water,
        quantity: 10,
        unit: 'bottles',
        minThreshold: 5,
        storage: 'Rack A',
        location: 'Room 1',
      );

      await controller.receiveStock(item.id, 6, note: 'Weekly delivery');
      expect(controller.findItemById(item.id)!.quantity, 16);
      expect(controller.logs.first.action, LogActionType.received);
      expect(controller.logs.first.delta, 6);
      expect(controller.logs.first.resultingQuantity, 16);
      expect(controller.logs.first.note, 'Weekly delivery');

      await controller.useStock(item.id, 4, note: 'Hydration station');
      expect(controller.findItemById(item.id)!.quantity, 12);
      expect(controller.logs.first.action, LogActionType.used);
      expect(controller.logs.first.delta, -4);
      expect(controller.logs.first.resultingQuantity, 12);
      expect(controller.logs.first.note, 'Hydration station');
    });

    test('moveItem relocates full record and validates invalid moves',
        () async {
      final item = await controller.addItem(
        name: 'Folding Cots',
        category: SupplyCategory.other,
        quantity: 8,
        unit: 'units',
        minThreshold: 4,
        storage: 'Rack B',
        location: 'Storage Room A',
      );

      final emptyResult = await controller.moveItem(
        item.id,
        newStorage: '',
        newLocation: '',
      );
      expect(emptyResult.isSuccess, isFalse);

      final sameResult = await controller.moveItem(
        item.id,
        newStorage: 'Rack B',
        newLocation: 'Storage Room A',
      );
      expect(sameResult.isSuccess, isFalse);

      final tooManyResult = await controller.moveItem(
        item.id,
        newStorage: 'Shelf 1',
        newLocation: 'Main Hall',
        moveQuantity: 20,
      );
      expect(tooManyResult.isSuccess, isFalse);

      final fullMove = await controller.moveItem(
        item.id,
        newStorage: 'Shelf 1',
        newLocation: 'Main Hall',
        note: 'Ready for shelter setup',
      );
      expect(fullMove.isSuccess, isTrue);
      expect(fullMove.relocatedInPlace, isTrue);
      expect(fullMove.destinationItem, isNull);

      final updated = controller.findItemById(item.id)!;
      expect(updated.quantity, 8);
      expect(updated.storage, 'Shelf 1');
      expect(updated.location, 'Main Hall');
      expect(controller.logs.first.action, LogActionType.moved);
      expect(controller.logs.first.delta, 0);
      expect(controller.logs.first.resultingQuantity, 8);
      expect(controller.logs.first.fromLocation, 'Rack B • Storage Room A');
      expect(controller.logs.first.toLocation, 'Shelf 1 • Main Hall');
    });

    test('moveItem partial transfer creates and merges destination record',
        () async {
      final source = await controller.addItem(
        name: 'Sterile Gauze',
        category: SupplyCategory.firstAid,
        quantity: 12,
        unit: 'packs',
        minThreshold: 4,
        storage: 'Wall Cabinet',
        location: 'Main Hall',
      );

      final firstMove = await controller.moveItem(
        source.id,
        newStorage: 'Blue Tote',
        newLocation: 'West Shelter',
        moveQuantity: 5,
      );
      expect(firstMove.isSuccess, isTrue);
      expect(firstMove.relocatedInPlace, isFalse);
      expect(firstMove.destinationItem, isNotNull);

      final destId = firstMove.destinationItem!.id;
      expect(controller.findItemById(source.id)!.quantity, 7);
      expect(controller.findItemById(destId)!.quantity, 5);
      expect(controller.findItemById(destId)!.location, 'West Shelter');
      expect(controller.logs.first.action, LogActionType.moved);
      expect(controller.logs.first.delta, -5);
      expect(controller.logs.first.resultingQuantity, 7);

      final secondMove = await controller.moveItem(
        source.id,
        newStorage: 'Blue Tote',
        newLocation: 'West Shelter',
        moveQuantity: 2,
      );
      expect(secondMove.isSuccess, isTrue);
      expect(secondMove.destinationItem!.id, destId);
      expect(controller.findItemById(source.id)!.quantity, 5);
      expect(controller.findItemById(destId)!.quantity, 7);
    });

    test('updateItem respects actionOverride and records location changes',
        () async {
      final item = await controller.addItem(
        name: 'Tarp Sheets',
        category: SupplyCategory.tools,
        quantity: 10,
        unit: 'sheets',
        minThreshold: 4,
        storage: 'Bin 2',
        location: 'Outdoor Shed',
      );

      await controller.updateItem(
        item.copyWith(quantity: 14, notes: 'Restocked before storm'),
        note: 'Donor pallet',
        actionOverride: LogActionType.received,
      );
      expect(controller.findItemById(item.id)!.quantity, 14);
      expect(controller.logs.first.action, LogActionType.received);
      expect(controller.logs.first.delta, 4);
      expect(controller.logs.first.note, 'Donor pallet');

      await controller.updateItem(
        controller.findItemById(item.id)!.copyWith(quantity: 11),
        note: 'Roof patch team',
        actionOverride: LogActionType.used,
      );
      expect(controller.findItemById(item.id)!.quantity, 11);
      expect(controller.logs.first.action, LogActionType.used);
      expect(controller.logs.first.delta, -3);

      await controller.updateItem(
        controller
            .findItemById(item.id)!
            .copyWith(storage: 'Shelf 1', location: 'Main Hall'),
        note: 'Moved indoors',
        actionOverride: LogActionType.moved,
      );
      expect(controller.findItemById(item.id)!.quantity, 11);
      expect(controller.logs.first.action, LogActionType.moved);
      expect(controller.logs.first.delta, 0);
      expect(controller.logs.first.fromLocation, 'Bin 2 • Outdoor Shed');
      expect(controller.logs.first.toLocation, 'Shelf 1 • Main Hall');
    });
  });
}
