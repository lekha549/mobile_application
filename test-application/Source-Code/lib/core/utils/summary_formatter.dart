import '../../models/safety_guide.dart';
import '../../models/supply_item.dart';
import 'date_utils.dart';

/// Builds a clear, plain-text readiness report suitable for copying or sharing.
class SummaryFormatter {
  SummaryFormatter._();

  static String buildStatusReport({
    required List<SupplyItem> items,
    required List<SafetyGuide> guides,
    DateTime? generatedAt,
  }) {
    final now = generatedAt ?? DateTime.now();
    final outOfStock = <SupplyItem>[];
    final expired = <SupplyItem>[];
    final low = <SupplyItem>[];
    final expiringSoon = <SupplyItem>[];
    var okCount = 0;

    for (final item in items) {
      switch (item.statusAt(now)) {
        case StockStatus.outOfStock:
          outOfStock.add(item);
        case StockStatus.expired:
          expired.add(item);
        case StockStatus.low:
          low.add(item);
        case StockStatus.expiringSoon:
          expiringSoon.add(item);
        case StockStatus.ok:
          okCount++;
      }
    }

    final totalUnits = items.fold<int>(0, (sum, item) => sum + item.quantity);
    final readinessPct =
        items.isEmpty ? 0 : ((okCount / items.length) * 100).round();

    final totalSteps = guides.fold<int>(0, (sum, g) => sum + g.steps.length);
    final doneSteps = guides.fold<int>(
      0,
      (sum, g) => sum + g.completedStepsCount,
    );

    final buffer = StringBuffer()
      ..writeln('STOCKA — COMMUNITY SUPPLY STATUS SUMMARY')
      ..writeln('Generated: ${StockaDateUtils.formatDateTime(now)}')
      ..writeln('----------------------------------------')
      ..writeln('Total Records: ${items.length} ($totalUnits total units)')
      ..writeln('Readiness Score: $readinessPct% ($okCount ready)')
      ..writeln(
        'Checklists Completed: $doneSteps / $totalSteps steps',
      )
      ..writeln()
      ..writeln('HEALTH BREAKDOWN')
      ..writeln('- Ready (OK): $okCount')
      ..writeln('- Low Stock: ${low.length}')
      ..writeln('- Expiring Soon: ${expiringSoon.length}')
      ..writeln('- Out of Stock: ${outOfStock.length}')
      ..writeln('- Expired: ${expired.length}');

    void writeSection(String heading, List<SupplyItem> sectionItems) {
      if (sectionItems.isEmpty) return;
      buffer
        ..writeln()
        ..writeln(heading);
      for (final item in sectionItems) {
        final expiryNote = item.expiryDate != null
            ? ' | ${StockaDateUtils.formatRelativeExpiry(item.expiryDate!, from: now)}'
            : '';
        final storageNote =
            item.storage.trim().isNotEmpty ? ' | ${item.storage.trim()}' : '';
        final locationNote =
            item.location.trim().isNotEmpty ? ' | ${item.location.trim()}' : '';
        buffer.writeln(
          '- ${item.name}: ${item.quantity} ${item.unit} '
          '(min ${item.minThreshold})$storageNote$locationNote$expiryNote',
        );
      }
    }

    writeSection('CRITICAL: OUT OF STOCK', outOfStock);
    writeSection('CRITICAL: EXPIRED', expired);
    writeSection('ATTENTION: LOW STOCK', low);
    writeSection('ATTENTION: EXPIRING SOON', expiringSoon);

    if (items.isEmpty) {
      buffer
        ..writeln()
        ..writeln('No supply records have been added yet.');
    } else if (outOfStock.isEmpty &&
        expired.isEmpty &&
        low.isEmpty &&
        expiringSoon.isEmpty) {
      buffer
        ..writeln()
        ..writeln('All recorded supplies are stocked and within expiry dates.');
    }

    return buffer.toString().trimRight();
  }
}
