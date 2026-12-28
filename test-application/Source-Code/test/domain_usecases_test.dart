import 'package:flutter_test/flutter_test.dart';
import 'package:stocka/core/constants/app_enums.dart';
import 'package:stocka/features/inventory/domain/entities/category.dart';
import 'package:stocka/features/inventory/domain/entities/product.dart';
import 'package:stocka/features/inventory/domain/entities/stock_movement.dart';
import 'package:stocka/features/inventory/domain/entities/supplier.dart';
import 'package:stocka/features/inventory/domain/usecases/analytics_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/backup_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/product_usecases.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 26, 10, 0);

  final Category electronics = Category(
    id: 'cat_1',
    name: 'Electronics',
    colorValue: 0xFF0F766E,
    createdAt: now,
  );

  final Supplier apex = Supplier(
    id: 'sup_1',
    name: 'Apex Tech',
    createdAt: now,
  );

  final List<Product> products = <Product>[
    Product(
      id: 'p1',
      name: 'Mechanical Keyboard',
      sku: 'KB-001',
      categoryId: 'cat_1',
      supplierId: 'sup_1',
      costPrice: 50,
      sellingPrice: 100,
      quantity: 10,
      reorderPoint: 5,
      createdAt: now,
      updatedAt: now,
    ),
    Product(
      id: 'p2',
      name: 'Wireless Mouse',
      sku: 'MS-002',
      categoryId: 'cat_1',
      costPrice: 20,
      sellingPrice: 40,
      quantity: 3,
      reorderPoint: 5,
      createdAt: now,
      updatedAt: now.subtract(const Duration(hours: 2)),
    ),
    Product(
      id: 'p3',
      name: 'USB-C Dock',
      sku: 'DK-003',
      costPrice: 30,
      sellingPrice: 60,
      quantity: 0,
      reorderPoint: 4,
      createdAt: now,
      updatedAt: now.subtract(const Duration(days: 1)),
    ),
  ];

  group('FilterProductsUseCase', () {
    const FilterProductsUseCase filter = FilterProductsUseCase();

    test('filters by query across name, SKU, and supplier', () {
      expect(
        filter(
          products: products,
          query: 'apex',
          supplierNames: <String, String>{'sup_1': 'Apex Tech'},
        ).map((Product p) => p.id),
        <String>['p1'],
      );
      expect(
        filter(products: products, query: 'dk-003').map((Product p) => p.id),
        <String>['p3'],
      );
    });

    test('filters by stock status and sorts by quantity ascending', () {
      final List<Product> low = filter(
        products: products,
        status: StockStatus.lowStock,
      );
      expect(low.map((Product p) => p.id), <String>['p2']);

      final List<Product> sorted = filter(
        products: products,
        sortBy: ProductSortOption.quantityAsc,
      );
      expect(sorted.map((Product p) => p.id), <String>['p3', 'p2', 'p1']);
    });
  });

  group('ComputeInventorySummaryUseCase', () {
    const ComputeInventorySummaryUseCase compute =
        ComputeInventorySummaryUseCase();

    test('calculates totals, margins, alerts, and breakdowns accurately', () {
      final summary = compute(
        products: products,
        categories: <Category>[electronics],
        suppliers: <Supplier>[apex],
        movements: <StockMovement>[
          StockMovement(
            id: 'm1',
            productId: 'p1',
            productName: 'Mechanical Keyboard',
            productSku: 'KB-001',
            type: MovementType.stockIn,
            quantityDelta: 12,
            previousQuantity: 0,
            newQuantity: 12,
            unitPrice: 50,
            createdAt: DateTime.now(),
          ),
          StockMovement(
            id: 'm2',
            productId: 'p1',
            productName: 'Mechanical Keyboard',
            productSku: 'KB-001',
            type: MovementType.sale,
            quantityDelta: -2,
            previousQuantity: 12,
            newQuantity: 10,
            unitPrice: 100,
            createdAt: DateTime.now(),
          ),
        ],
      );

      expect(summary.totalSkus, 3);
      expect(summary.totalUnits, 13);
      expect(summary.availableItemsCount, 2);
      expect(summary.availableUnits, 13);
      expect(summary.expiredCount, 0);
      expect(summary.totalCostValue, 560); // 500 + 60 + 0
      expect(summary.totalRetailValue, 1120); // 1000 + 120 + 0
      expect(summary.potentialProfit, 560);
      expect(summary.averageMarginPercent, 50);
      expect(summary.inStockCount, 1);
      expect(summary.lowStockCount, 1);
      expect(summary.outOfStockCount, 1);
      expect(summary.alertCount, 2);
      expect(summary.totalInUnits, 12);
      expect(summary.totalOutUnits, 2);
      expect(summary.categoryBreakdowns.length, 2);
      expect(summary.last7DaysStats.length, 7);
    });
  });

  group('CSV exporters', () {
    test('escapes commas and quotes in inventory CSV', () {
      const BuildInventoryCsvUseCase builder = BuildInventoryCsvUseCase();
      final String csv = builder(
        products: <Product>[
          products.first.copyWith(name: 'Keyboard, "Pro" Edition'),
        ],
        categories: <Category>[electronics],
        suppliers: <Supplier>[apex],
      );

      expect(csv, contains('"Keyboard, ""Pro"" Edition"'));
      expect(csv, contains('Electronics'));
      expect(csv, contains('Apex Tech'));
    });
  });
}
