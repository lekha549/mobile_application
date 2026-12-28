class CategoryBreakdown {
  const CategoryBreakdown({
    required this.categoryName,
    required this.colorValue,
    required this.productCount,
    required this.totalUnits,
    required this.inventoryValue,
  });

  final String categoryName;
  final int colorValue;
  final int productCount;
  final int totalUnits;
  final double inventoryValue;
}

class DailyMovementStat {
  const DailyMovementStat({
    required this.date,
    required this.stockInUnits,
    required this.stockOutUnits,
  });

  final DateTime date;
  final int stockInUnits;
  final int stockOutUnits;
}

class InventorySummary {
  const InventorySummary({
    required this.totalSkus,
    required this.totalUnits,
    required this.availableItemsCount,
    required this.availableUnits,
    required this.totalCostValue,
    required this.totalRetailValue,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.inStockCount,
    required this.expiredCount,
    required this.expiredUnits,
    required this.expiringSoonCount,
    required this.supplierCount,
    required this.categoryCount,
    required this.totalMovementsCount,
    required this.totalInUnits,
    required this.totalOutUnits,
    required this.categoryBreakdowns,
    required this.last7DaysStats,
  });

  final int totalSkus;
  final int totalUnits;
  final int availableItemsCount;
  final int availableUnits;
  final double totalCostValue;
  final double totalRetailValue;
  final int lowStockCount;
  final int outOfStockCount;
  final int inStockCount;
  final int expiredCount;
  final int expiredUnits;
  final int expiringSoonCount;
  final int supplierCount;
  final int categoryCount;
  final int totalMovementsCount;
  final int totalInUnits;
  final int totalOutUnits;
  final List<CategoryBreakdown> categoryBreakdowns;
  final List<DailyMovementStat> last7DaysStats;

  double get potentialProfit => totalRetailValue - totalCostValue;
  double get averageMarginPercent => totalRetailValue <= 0
      ? 0
      : ((totalRetailValue - totalCostValue) / totalRetailValue) * 100;
  int get alertCount => lowStockCount + outOfStockCount + expiredCount;
}
