import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocka/core/utils/password_hasher.dart';
import 'package:stocka/models/app_settings.dart';
import 'package:stocka/models/incident.dart';
import 'package:stocka/models/inventory_log_entry.dart';
import 'package:stocka/models/organization.dart';
import 'package:stocka/models/safety_guide.dart';
import 'package:stocka/models/supply_item.dart';
import 'package:stocka/models/user_account.dart';

void main() {
  final refDate = DateTime(2026, 6, 15);

  group('SupplyItem status computation', () {
    SupplyItem buildItem({
      required int quantity,
      int minThreshold = 5,
      DateTime? expiryDate,
    }) {
      return SupplyItem(
        id: 'test-1',
        name: 'Drinking Water',
        category: SupplyCategory.water,
        quantity: quantity,
        unit: 'liters',
        minThreshold: minThreshold,
        location: 'Room A',
        notes: '',
        expiryDate: expiryDate,
        updatedAt: refDate,
      );
    }

    test('returns outOfStock when quantity is zero', () {
      final item = buildItem(
        quantity: 0,
        expiryDate: refDate.subtract(const Duration(days: 5)),
      );
      expect(item.statusAt(refDate), StockStatus.outOfStock);
    });

    test('returns expired when expiry date is in the past', () {
      final item = buildItem(
        quantity: 10,
        expiryDate: refDate.subtract(const Duration(days: 1)),
      );
      expect(item.statusAt(refDate), StockStatus.expired);
    });

    test('returns low when quantity is at or below minimum threshold', () {
      final item = buildItem(quantity: 5, minThreshold: 5);
      expect(item.statusAt(refDate), StockStatus.low);
    });

    test('returns expiringSoon when expiry is within 30 days', () {
      final item = buildItem(
        quantity: 10,
        expiryDate: refDate.add(const Duration(days: 30)),
      );
      expect(item.statusAt(refDate), StockStatus.expiringSoon);
    });

    test('returns ok when quantity and expiry are healthy', () {
      final item = buildItem(
        quantity: 12,
        expiryDate: refDate.add(const Duration(days: 90)),
      );
      expect(item.statusAt(refDate), StockStatus.ok);
    });
  });

  group('JSON serialization round-trip', () {
    test('SupplyItem survives toJson/fromJson', () {
      final original = SupplyItem(
        id: 'id-1',
        name: 'First Aid Kit',
        category: SupplyCategory.firstAid,
        quantity: 3,
        unit: 'kits',
        minThreshold: 2,
        storage: 'Wall Cabinet',
        location: 'Main Hall',
        expiryDate: DateTime(2027, 1, 10),
        notes: 'Check gauze seals',
        updatedAt: refDate,
      );

      final restored = SupplyItem.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.category, original.category);
      expect(restored.quantity, original.quantity);
      expect(restored.unit, original.unit);
      expect(restored.minThreshold, original.minThreshold);
      expect(restored.storage, original.storage);
      expect(restored.location, original.location);
      expect(restored.expiryDate, original.expiryDate);
      expect(restored.notes, original.notes);
    });

    test('SupplyCategory includes common emergency categories', () {
      final labels = SupplyCategory.values.map((c) => c.label).toSet();
      expect(
        labels,
        containsAll([
          'Food',
          'Water',
          'Medicine',
          'Hygiene',
          'Shelter',
          'Equipment',
        ]),
      );
      expect(SupplyCategory.fromName('medicine'), SupplyCategory.medicine);
      expect(SupplyCategory.fromName('shelter'), SupplyCategory.shelter);
      expect(SupplyCategory.fromName('equipment'), SupplyCategory.equipment);
    });

    test('InventoryLogEntry survives toJson/fromJson', () {
      final entry = InventoryLogEntry(
        id: 'log-1',
        itemId: 'id-1',
        itemName: 'First Aid Kit',
        action: LogActionType.restocked,
        delta: 2,
        resultingQuantity: 5,
        note: 'Delivery received',
        timestamp: refDate,
        actorName: 'Maya Lin',
        actorRole: 'Coordinator',
      );

      final restored = InventoryLogEntry.fromJson(entry.toJson());
      expect(restored.action, LogActionType.restocked);
      expect(restored.delta, 2);
      expect(restored.resultingQuantity, 5);
      expect(restored.actorName, 'Maya Lin');
      expect(restored.actorRole, 'Coordinator');
      expect(restored.fromLocation, isEmpty);
      expect(restored.toLocation, isEmpty);
    });

    test('InventoryLogEntry preserves received and moved location fields', () {
      final received = InventoryLogEntry(
        id: 'log-rec',
        itemId: 'id-1',
        itemName: 'Drinking Water',
        action: LogActionType.received,
        delta: 10,
        resultingQuantity: 30,
        note: 'Donor drop-off',
        timestamp: refDate,
      );
      final moved = InventoryLogEntry(
        id: 'log-mov',
        itemId: 'id-1',
        itemName: 'Drinking Water',
        action: LogActionType.moved,
        delta: -5,
        resultingQuantity: 25,
        note: 'Relocated to annex',
        fromLocation: 'Rack A • Room 1',
        toLocation: 'Shelf 2 • Main Hall',
        timestamp: refDate,
      );

      final restoredRec = InventoryLogEntry.fromJson(received.toJson());
      expect(restoredRec.action, LogActionType.received);
      expect(restoredRec.delta, 10);
      expect(restoredRec.resultingQuantity, 30);
      expect(restoredRec.hasLocationChange, isFalse);

      final restoredMov = InventoryLogEntry.fromJson(moved.toJson());
      expect(restoredMov.action, LogActionType.moved);
      expect(restoredMov.delta, -5);
      expect(restoredMov.resultingQuantity, 25);
      expect(restoredMov.fromLocation, 'Rack A • Room 1');
      expect(restoredMov.toLocation, 'Shelf 2 • Main Hall');
      expect(restoredMov.hasLocationChange, isTrue);
    });

    test('UserAccount survives toJson/fromJson and PasswordHasher verifies', () {
      final salt1 = PasswordHasher.generateSalt();
      final salt2 = PasswordHasher.generateSalt();
      final hash1 = PasswordHasher.hashPassword('SecurePass1!', salt1);
      final hash2 = PasswordHasher.hashPassword('SecurePass1!', salt2);
      expect(hash1, isNot(hash2));
      expect(
        PasswordHasher.verifyPassword(
          password: 'SecurePass1!',
          salt: salt1,
          expectedHash: hash1,
        ),
        isTrue,
      );
      expect(
        PasswordHasher.verifyPassword(
          password: 'WrongPassword',
          salt: salt1,
          expectedHash: hash1,
        ),
        isFalse,
      );

      final account = UserAccount(
        id: 'u-1',
        fullName: 'Maya Lin',
        email: 'maya@relief.org',
        role: UserRole.coordinator,
        organizationName: 'Oakridge Hub',
        passwordHash: hash1,
        passwordSalt: salt1,
        createdAt: refDate,
      );

      final restored = UserAccount.fromJson(account.toJson());
      expect(restored.email, 'maya@relief.org');
      expect(restored.role, UserRole.coordinator);
      expect(restored.organizationName, 'Oakridge Hub');
      expect(restored.initials, 'ML');
      expect(restored.displaySubtitle, 'Coordinator • Oakridge Hub');
    });

    test('SafetyGuide survives toJson/fromJson', () {
      const guide = SafetyGuide(
        id: 'guide-1',
        phase: GuidePhase.duringIncident,
        title: 'Distribution',
        summary: 'Safe supply handover',
        keyTips: ['Prioritize water'],
        steps: [
          ChecklistStep(id: 's1', text: 'Open cabinet', isDone: true),
          ChecklistStep(id: 's2', text: 'Log usage', isDone: false),
        ],
      );

      final restored = SafetyGuide.fromJson(guide.toJson());
      expect(restored.phase, GuidePhase.duringIncident);
      expect(restored.completedStepsCount, 1);
      expect(restored.progress, 0.5);
    });

    test('AppSettings survives toJson/fromJson', () {
      const settings = AppSettings(
        themeMode: ThemeMode.dark,
        seeded: true,
        hasCompletedOnboarding: true,
      );
      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.themeMode, ThemeMode.dark);
      expect(restored.seeded, isTrue);
      expect(restored.hasCompletedOnboarding, isTrue);
    });

    test('AppSettings defaults onboarding flag to false for older saves', () {
      final restored = AppSettings.fromJson(const {
        'themeMode': 'light',
        'seeded': true,
      });
      expect(restored.themeMode, ThemeMode.light);
      expect(restored.hasCompletedOnboarding, isFalse);
    });

    test('Organization survives toJson/fromJson and invite codes format cleanly',
        () {
      final code = InviteCodeGenerator.generate();
      expect(RegExp(r'^STK-[A-Z0-9]{4}-[A-Z0-9]{4}$').hasMatch(code), isTrue);
      expect(InviteCodeGenerator.normalize('  oak-2026-demo '), 'OAK-2026-DEMO');

      final org = Organization(
        id: 'org-1',
        name: 'Harborview Relief',
        inviteCode: code,
        description: 'Westside team',
        createdByUserId: 'u-1',
        memberUserIds: const ['u-1', 'u-2'],
        createdAt: refDate,
      );
      final restored = Organization.fromJson(org.toJson());
      expect(restored.name, 'Harborview Relief');
      expect(restored.inviteCode, code);
      expect(restored.memberCount, 2);
      expect(restored.description, 'Westside team');
    });

    test('Incident survives toJson/fromJson', () {
      final incident = Incident(
        id: 'inc-1',
        title: 'Power Outage',
        location: 'North Hall',
        severity: IncidentSeverity.high,
        status: IncidentStatus.active,
        notes: 'Deploy LED lights',
        startedAt: refDate,
      );

      final restored = Incident.fromJson(incident.toJson());
      expect(restored.title, 'Power Outage');
      expect(restored.severity, IncidentSeverity.high);
      expect(restored.status, IncidentStatus.active);
      expect(restored.resolvedAt, isNull);
    });
  });
}
