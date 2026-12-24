import '../models/incident.dart';
import '../models/inventory_log_entry.dart';
import '../models/organization.dart';
import '../models/safety_guide.dart';
import '../models/supply_item.dart';

/// Starter records and practical safety guidance loaded on first launch.
class SeedData {
  SeedData._();

  static const String demoOrganizationId = 'org-oakridge-demo';
  static const String demoInviteCode = 'OAK-2026-DEMO';

  static List<Organization> starterOrganizations({DateTime? now}) {
    final ref = now ?? DateTime.now();
    return [
      Organization(
        id: demoOrganizationId,
        name: 'Oakridge Community Relief',
        inviteCode: demoInviteCode,
        description:
            'Sample neighborhood emergency hub. Use this code to preview '
            'joining an organization offline.',
        createdByUserId: 'system-seed',
        memberUserIds: const [],
        createdAt: ref.subtract(const Duration(days: 30)),
      ),
    ];
  }

  static List<Incident> starterIncidents({DateTime? now}) {
    final ref = now ?? DateTime.now();
    return [
      Incident(
        id: 'inc-power-01',
        title: 'Power Outage — North Sector',
        location: 'Community Hall & Annex',
        severity: IncidentSeverity.high,
        status: IncidentStatus.active,
        notes:
            'Backup LED lighting deployed. Monitor AA battery reserves and '
            'check in on senior residents every 2 hours.',
        startedAt: ref.subtract(const Duration(hours: 3)),
      ),
      Incident(
        id: 'inc-rain-02',
        title: 'Heavy Rain Drainage Advisory',
        location: 'Storage Room A — Loading Bay',
        severity: IncidentSeverity.moderate,
        status: IncidentStatus.monitoring,
        notes:
            'Verify water jerrycans and dry rations remain elevated off the '
            'floor until the advisory clears.',
        startedAt: ref.subtract(const Duration(hours: 9)),
      ),
      Incident(
        id: 'inc-heat-03',
        title: 'Heatwave Hydration Check',
        location: 'Eastside Senior Center',
        severity: IncidentSeverity.low,
        status: IncidentStatus.resolved,
        notes: 'Distributed drinking water reserves; all stations cleared.',
        startedAt: ref.subtract(const Duration(days: 4)),
        resolvedAt: ref.subtract(const Duration(days: 3, hours: 18)),
      ),
    ];
  }

  static List<SupplyItem> starterItems({DateTime? now}) {
    final ref = now ?? DateTime.now();
    return [
      SupplyItem(
        id: 'item-water-01',
        name: 'Drinking Water (5L Jerrycans)',
        category: SupplyCategory.water,
        quantity: 28,
        unit: 'liters',
        minThreshold: 20,
        storage: 'Bottom Rack',
        location: 'Storage Room A',
        expiryDate: ref.add(const Duration(days: 180)),
        notes: 'Keep sealed and away from direct sunlight. Rotate twice a year.',
        updatedAt: ref.subtract(const Duration(days: 2)),
      ),
      SupplyItem(
        id: 'item-food-01',
        name: 'Canned Beans & Lentils',
        category: SupplyCategory.food,
        quantity: 14,
        unit: 'cans',
        minThreshold: 20,
        storage: 'Shelf 2',
        location: 'Pantry',
        expiryDate: ref.add(const Duration(days: 240)),
        notes: 'Include manual can opener in the same crate.',
        updatedAt: ref.subtract(const Duration(days: 3)),
      ),
      SupplyItem(
        id: 'item-aid-01',
        name: 'Trauma First-Aid Kits',
        category: SupplyCategory.firstAid,
        quantity: 4,
        unit: 'kits',
        minThreshold: 3,
        storage: 'Wall Cabinet',
        location: 'Main Hall',
        expiryDate: ref.add(const Duration(days: 19)),
        notes: 'Check antiseptic wipes and sterile gauze seals before expiry.',
        updatedAt: ref.subtract(const Duration(days: 1)),
      ),
      SupplyItem(
        id: 'item-power-01',
        name: 'LED Flashlights',
        category: SupplyCategory.powerLight,
        quantity: 6,
        unit: 'units',
        minThreshold: 4,
        storage: 'Blue Tote',
        location: 'Main Hall',
        notes: 'Tested monthly. Store spare batteries separately.',
        updatedAt: ref.subtract(const Duration(days: 5)),
      ),
      SupplyItem(
        id: 'item-power-02',
        name: 'AA Alkaline Batteries',
        category: SupplyCategory.powerLight,
        quantity: 0,
        unit: 'packs',
        minThreshold: 4,
        storage: 'Blue Tote',
        location: 'Main Hall',
        expiryDate: ref.add(const Duration(days: 500)),
        notes: 'Depleted during last drill — reorder immediately.',
        updatedAt: ref.subtract(const Duration(hours: 14)),
      ),
      SupplyItem(
        id: 'item-hygiene-01',
        name: 'Alcohol Hand Sanitizer (500ml)',
        category: SupplyCategory.hygiene,
        quantity: 9,
        unit: 'bottles',
        minThreshold: 6,
        storage: 'Supply Drawer',
        location: 'Reception Desk',
        expiryDate: ref.subtract(const Duration(days: 4)),
        notes: 'Replace expired batch with newly sealed stock.',
        updatedAt: ref.subtract(const Duration(days: 6)),
      ),
      SupplyItem(
        id: 'item-tools-01',
        name: 'Utility Gloves (Heavy Duty)',
        category: SupplyCategory.tools,
        quantity: 10,
        unit: 'pairs',
        minThreshold: 6,
        storage: 'Bin 1',
        location: 'Outdoor Shed',
        notes: 'Assorted medium and large sizes for cleanup volunteers.',
        updatedAt: ref.subtract(const Duration(days: 9)),
      ),
      SupplyItem(
        id: 'item-food-02',
        name: 'High-Energy Dry Rations',
        category: SupplyCategory.food,
        quantity: 18,
        unit: 'packs',
        minThreshold: 12,
        storage: 'Shelf 1',
        location: 'Pantry',
        expiryDate: ref.add(const Duration(days: 120)),
        notes: 'Ready-to-eat sealed foil pouches. No cooking needed.',
        updatedAt: ref.subtract(const Duration(days: 4)),
      ),
      SupplyItem(
        id: 'item-med-01',
        name: 'Oral Rehydration Salts (ORS)',
        category: SupplyCategory.medicine,
        quantity: 24,
        unit: 'packs',
        minThreshold: 12,
        storage: 'Wall Cabinet',
        location: 'Main Hall',
        expiryDate: ref.add(const Duration(days: 150)),
        notes: 'Store dry below 25°C. Check seals before distribution.',
        updatedAt: ref.subtract(const Duration(days: 2)),
      ),
      SupplyItem(
        id: 'item-shelter-01',
        name: 'Thermal Emergency Blankets',
        category: SupplyCategory.shelter,
        quantity: 16,
        unit: 'blankets',
        minThreshold: 10,
        storage: 'Crate',
        location: 'Storage Room A',
        notes: 'Compact Mylar foil blankets for cold-weather shelter setups.',
        updatedAt: ref.subtract(const Duration(days: 3)),
      ),
      SupplyItem(
        id: 'item-equip-01',
        name: 'Two-Way Radio Sets',
        category: SupplyCategory.equipment,
        quantity: 5,
        unit: 'sets',
        minThreshold: 3,
        storage: 'Shelf 1',
        location: 'Command Desk',
        notes: 'Includes charging dock and channel guide for coordinators.',
        updatedAt: ref.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static List<InventoryLogEntry> starterLogs({DateTime? now}) {
    final ref = now ?? DateTime.now();
    return [
      InventoryLogEntry(
        id: 'log-01',
        itemId: 'item-power-02',
        itemName: 'AA Alkaline Batteries',
        action: LogActionType.used,
        delta: -2,
        resultingQuantity: 0,
        note: 'Used during evening lighting readiness drill.',
        timestamp: ref.subtract(const Duration(hours: 14)),
      ),
      InventoryLogEntry(
        id: 'log-02',
        itemId: 'item-aid-01',
        itemName: 'Trauma First-Aid Kits',
        action: LogActionType.edited,
        delta: 0,
        resultingQuantity: 4,
        note: 'Flagged upcoming expiry check for antiseptic packs.',
        timestamp: ref.subtract(const Duration(days: 1)),
      ),
      InventoryLogEntry(
        id: 'log-03',
        itemId: 'item-water-01',
        itemName: 'Drinking Water (5L Jerrycans)',
        action: LogActionType.restocked,
        delta: 10,
        resultingQuantity: 28,
        note: 'Added fresh sealed jerrycans from monthly delivery.',
        timestamp: ref.subtract(const Duration(days: 2)),
      ),
      InventoryLogEntry(
        id: 'log-05',
        itemId: 'item-food-02',
        itemName: 'High-Energy Dry Rations',
        action: LogActionType.received,
        delta: 6,
        resultingQuantity: 18,
        note: 'Received donation shipment from regional food bank.',
        timestamp: ref.subtract(const Duration(hours: 20)),
      ),
      InventoryLogEntry(
        id: 'log-06',
        itemId: 'item-tools-01',
        itemName: 'Utility Gloves (Heavy Duty)',
        action: LogActionType.moved,
        delta: 0,
        resultingQuantity: 10,
        note: 'Moved all 10 pairs for faster cleanup staging.',
        fromLocation: 'Shelf 2 • Main Hall',
        toLocation: 'Bin 1 • Outdoor Shed',
        timestamp: ref.subtract(const Duration(days: 1, hours: 6)),
      ),
      InventoryLogEntry(
        id: 'log-04',
        itemId: 'item-food-01',
        itemName: 'Canned Beans & Lentils',
        action: LogActionType.used,
        delta: -6,
        resultingQuantity: 14,
        note: 'Issued to neighborhood outreach meal kit.',
        timestamp: ref.subtract(const Duration(days: 3)),
      ),
    ];
  }

  static List<SafetyGuide> starterGuides() {
    return const [
      SafetyGuide(
        id: 'guide-before-01',
        phase: GuidePhase.beforeIncident,
        title: 'Monthly Supply Audit & Rotation',
        summary:
            'Keep essential stock accurate, accessible, and safe before an emergency happens.',
        keyTips: [
          'Place soonest-expiring items at the front of shelves (First Expired, First Out).',
          'Label storage bins clearly with category, minimum level, and last-checked date.',
          'Store water and dry food at least 15 cm off the floor in cool, dry areas.',
          'Assign one primary lead and one backup coordinator for each storage area.',
        ],
        steps: [
          ChecklistStep(
            id: 'step-b1-1',
            text: 'Count water, food, first-aid, lighting, and hygiene items.',
            isDone: true,
          ),
          ChecklistStep(
            id: 'step-b1-2',
            text: 'Check expiry dates and flag anything expiring within 30 days.',
            isDone: true,
          ),
          ChecklistStep(
            id: 'step-b1-3',
            text: 'Restock or log replacement orders for low and empty items.',
          ),
          ChecklistStep(
            id: 'step-b1-4',
            text: 'Test flashlights, radios, and manual openers for proper operation.',
          ),
          ChecklistStep(
            id: 'step-b1-5',
            text: 'Share an updated Status Summary with community coordinators.',
          ),
        ],
      ),
      SafetyGuide(
        id: 'guide-before-02',
        phase: GuidePhase.beforeIncident,
        title: 'Storage Site Safety Check',
        summary:
            'Prepare the physical space so supplies stay protected and easy to grab rapidly.',
        keyTips: [
          'Keep aisles at least 90 cm wide and completely clear of boxes or cords.',
          'Anchor tall shelving units to walls to prevent tipping during tremors.',
          'Post a laminated inventory map and emergency contact sheet near the door.',
        ],
        steps: [
          ChecklistStep(
            id: 'step-b2-1',
            text: 'Verify exits and walkways around supply racks are unobstructed.',
            isDone: true,
          ),
          ChecklistStep(
            id: 'step-b2-2',
            text: 'Check roofs, windows, and seals for leaks or pest entry points.',
          ),
          ChecklistStep(
            id: 'step-b2-3',
            text: 'Confirm fire extinguisher pressure gauge is in the green zone.',
          ),
          ChecklistStep(
            id: 'step-b2-4',
            text: 'Verify backup keys are stored with designated responders.',
          ),
        ],
      ),
      SafetyGuide(
        id: 'guide-during-01',
        phase: GuidePhase.duringIncident,
        title: 'Rapid Supply Distribution Protocol',
        summary:
            'Organize safe, fair, and traceable distribution while an incident is active.',
        keyTips: [
          'Prioritize drinking water, life-safety first aid, and lighting before non-essentials.',
          'Log every outgoing batch in Stocka right away so shortages surface early.',
          'Keep one volunteer on crowd flow and one on inventory tracking if possible.',
          'Set aside a small reserve for vulnerable residents, infants, and responders.',
        ],
        steps: [
          ChecklistStep(
            id: 'step-d1-1',
            text: 'Confirm the distribution area is safe, well-lit, and supervised.',
          ),
          ChecklistStep(
            id: 'step-d1-2',
            text: 'Open the Status tab to verify current water, food, and medical counts.',
          ),
          ChecklistStep(
            id: 'step-d1-3',
            text: 'Use quick − adjustments to record supplies handed out.',
          ),
          ChecklistStep(
            id: 'step-d1-4',
            text: 'Trigger a replenishment request whenever an item drops below minimum.',
          ),
          ChecklistStep(
            id: 'step-d1-5',
            text: 'Share a Status Summary snapshot at each shift handover.',
          ),
        ],
      ),
      SafetyGuide(
        id: 'guide-during-02',
        phase: GuidePhase.duringIncident,
        title: 'Power Outage & Water Safety Response',
        summary:
            'Protect health and preserve perishable reserves when utilities are disrupted.',
        keyTips: [
          'Avoid open flames near storage areas; rely on LED lanterns and flashlights.',
          'If tap water safety is uncertain, use sealed reserves or boil water before drinking.',
          'Keep refrigeration closed as much as possible to slow spoilage.',
        ],
        steps: [
          ChecklistStep(
            id: 'step-d2-1',
            text: 'Distribute flashlights and fresh batteries to team leads first.',
          ),
          ChecklistStep(
            id: 'step-d2-2',
            text: 'Inspect sealed water containers for leaks or contamination.',
          ),
          ChecklistStep(
            id: 'step-d2-3',
            text: 'Separate compromised or expired supplies into a quarantine bin.',
          ),
          ChecklistStep(
            id: 'step-d2-4',
            text: 'Record damaged or discarded items in the Activity log.',
          ),
        ],
      ),
    ];
  }
}
