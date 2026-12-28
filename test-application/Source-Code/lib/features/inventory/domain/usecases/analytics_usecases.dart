import '../../../../core/constants/app_enums.dart';
import '../entities/category.dart';
import '../entities/inventory_summary.dart';
import '../entities/product.dart';
import '../entities/stock_movement.dart';
import '../entities/supplier.dart';

class ComputeInventorySummaryUseCase {
  const ComputeInventorySummaryUseCase();

  InventorySummary call({
    required List<Product> products,
    required List<Category> categories,
    required List<Supplier> suppliers,
    required List<StockMovement> movements,
  }) {
    int totalUnits = 0;
    int availableItemsCount = 0;
    int availableUnits = 0;
    double totalCostValue = 0;
    double totalRetailValue = 0;
    int lowStockCount = 0;
    int outOfStockCount = 0;
    int inStockCount = 0;
    int expiredCount = 0;
    int expiredUnits = 0;
    int expiringSoonCount = 0;

    final Map<String, Category> categoryById = <String, Category>{
      for (final Category c in categories) c.id: c,
    };

    final Map<String, ({int count, int units, double value, int color, String name})>
        buckets = <String, ({int count, int units, double value, int color, String name})>{};

    for (final Product p in products) {
      totalUnits += p.quantity;
      totalCostValue += p.costValue;
      totalRetailValue += p.retailValue;

      if (p.isExpired) {
        expiredCount++;
        expiredUnits += p.quantity;
      } else if (p.isExpiringSoon) {
        expiringSoonCount++;
      }

      if (p.isAvailable) {
        availableItemsCount++;
        availableUnits += p.quantity;
      }

      switch (p.status) {
        case StockStatus.inStock:
          inStockCount++;
        case StockStatus.lowStock:
          lowStockCount++;
        case StockStatus.outOfStock:
          outOfStockCount++;
      }

      final Category? cat =
          p.categoryId != null ? categoryById[p.categoryId!] : null;
      final String key = cat?.id ?? '__uncategorized__';
      final String label = cat?.name ?? 'Uncategorized';
      final int color = cat?.colorValue ?? 0xFF64748B;

      final existing = buckets[key];
      buckets[key] = (
        count: (existing?.count ?? 0) + 1,
        units: (existing?.units ?? 0) + p.quantity,
        value: (existing?.value ?? 0) + p.retailValue,
        color: color,
        name: label,
      );
    }

    final List<CategoryBreakdown> breakdowns = buckets.values
        .map(
          (b) => CategoryBreakdown(
            categoryName: b.name,
            colorValue: b.color,
            productCount: b.count,
            totalUnits: b.units,
            inventoryValue: b.value,
          ),
        )
        .toList()
      ..sort((CategoryBreakdown a, CategoryBreakdown b) =>
          b.inventoryValue.compareTo(a.inventoryValue));

    int totalInUnits = 0;
    int totalOutUnits = 0;

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final Map<DateTime, ({int inQty, int outQty})> daily =
        <DateTime, ({int inQty, int outQty})>{};

    for (int i = 6; i >= 0; i--) {
      final DateTime day = today.subtract(Duration(days: i));
      daily[day] = (inQty: 0, outQty: 0);
    }

    for (final StockMovement m in movements) {
      if (m.quantityDelta > 0) {
        totalInUnits += m.quantityDelta;
      } else if (m.quantityDelta < 0) {
        totalOutUnits += m.quantityDelta.abs();
      }

      final DateTime key =
          DateTime(m.createdAt.year, m.createdAt.month, m.createdAt.day);
      final existing = daily[key];
      if (existing != null) {
        daily[key] = (
          inQty: existing.inQty + (m.quantityDelta > 0 ? m.quantityDelta : 0),
          outQty: existing.outQty +
              (m.quantityDelta < 0 ? m.quantityDelta.abs() : 0),
        );
      }
    }

    final List<DailyMovementStat> last7DaysStats = daily.entries
        .map(
          (MapEntry<DateTime, ({int inQty, int outQty})> e) =>
              DailyMovementStat(
            date: e.key,
            stockInUnits: e.value.inQty,
            stockOutUnits: e.value.outQty,
          ),
        )
        .toList()
      ..sort((DailyMovementStat a, DailyMovementStat b) =>
          a.date.compareTo(b.date));

    return InventorySummary(
      totalSkus: products.length,
      totalUnits: totalUnits,
      availableItemsCount: availableItemsCount,
      availableUnits: availableUnits,
      totalCostValue: totalCostValue,
      totalRetailValue: totalRetailValue,
      lowStockCount: lowStockCount,
      outOfStockCount: outOfStockCount,
      inStockCount: inStockCount,
      expiredCount: expiredCount,
      expiredUnits: expiredUnits,
      expiringSoonCount: expiringSoonCount,
      supplierCount: suppliers.length,
      categoryCount: categories.length,
      totalMovementsCount: movements.length,
      totalInUnits: totalInUnits,
      totalOutUnits: totalOutUnits,
      categoryBreakdowns: breakdowns,
      last7DaysStats: last7DaysStats,
    );
  }
}
