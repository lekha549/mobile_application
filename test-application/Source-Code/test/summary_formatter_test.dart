import 'package:flutter_test/flutter_test.dart';
import 'package:stocka/core/utils/summary_formatter.dart';
import 'package:stocka/models/safety_guide.dart';
import 'package:stocka/models/supply_item.dart';

void main() {
  test('builds readable plain-text report with attention sections', () {
    final now = DateTime(2026, 6, 15, 10, 30);
    final items = [
      SupplyItem(
        id: '1',
        name: 'Drinking Water',
        category: SupplyCategory.water,
        quantity: 20,
        unit: 'liters',
        minThreshold: 10,
        location: 'Room A',
        notes: '',
        updatedAt: now,
      ),
      SupplyItem(
        id: '2',
        name: 'AA Batteries',
        category: SupplyCategory.powerLight,
        quantity: 0,
        unit: 'packs',
        minThreshold: 4,
        location: 'Blue Tote',
        notes: '',
        updatedAt: now,
      ),
      SupplyItem(
        id: '3',
        name: 'Bandage Rolls',
        category: SupplyCategory.firstAid,
        quantity: 2,
        unit: 'rolls',
        minThreshold: 5,
        location: 'Cabinet',
        notes: '',
        updatedAt: now,
      ),
    ];

    const guides = [
      SafetyGuide(
        id: 'g1',
        phase: GuidePhase.beforeIncident,
        title: 'Audit',
        summary: 'Monthly check',
        keyTips: [],
        steps: [
          ChecklistStep(id: 's1', text: 'Count items', isDone: true),
          ChecklistStep(id: 's2', text: 'Check dates', isDone: false),
        ],
      ),
    ];

    final report = SummaryFormatter.buildStatusReport(
      items: items,
      guides: guides,
      generatedAt: now,
    );

    expect(report, contains('STOCKA — COMMUNITY SUPPLY STATUS SUMMARY'));
    expect(report, contains('Total Records: 3 (22 total units)'));
    expect(report, contains('Readiness Score: 33% (1 ready)'));
    expect(report, contains('Checklists Completed: 1 / 2 steps'));
    expect(report, contains('CRITICAL: OUT OF STOCK'));
    expect(report, contains('AA Batteries'));
    expect(report, contains('ATTENTION: LOW STOCK'));
    expect(report, contains('Bandage Rolls'));
  });
}
