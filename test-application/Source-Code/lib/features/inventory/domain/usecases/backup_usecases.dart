import '../../../../core/utils/export_service.dart';
import '../entities/category.dart';
import '../entities/product.dart';
import '../entities/stock_movement.dart';
import '../entities/supplier.dart';
import '../repositories/inventory_repository.dart';

class BuildInventoryCsvUseCase {
  const BuildInventoryCsvUseCase();

  String call({
    required List<Product> products,
    required List<Category> categories,
    required List<Supplier> suppliers,
  }) {
    final Map<String, String> catMap = <String, String>{
      for (final Category c in categories) c.id: c.name,
    };
    final Map<String, String> supMap = <String, String>{
      for (final Supplier s in suppliers) s.id: s.name,
    };

    final StringBuffer buffer = StringBuffer();
    buffer.writeln(
      'SKU,Name,Category,Supplier,Quantity,Unit,Reorder Point,Status,Cost Price,Selling Price,Retail Value,Location,Barcode,Updated At',
    );
    for (final Product p in products) {
      final List<String> cols = <String>[
        p.sku,
        p.name,
        p.categoryId != null ? (catMap[p.categoryId!] ?? '') : '',
        p.supplierId != null ? (supMap[p.supplierId!] ?? '') : '',
        p.quantity.toString(),
        p.unit,
        p.reorderPoint.toString(),
        p.status.label,
        p.costPrice.toStringAsFixed(2),
        p.sellingPrice.toStringAsFixed(2),
        p.retailValue.toStringAsFixed(2),
        p.location,
        p.barcode,
        p.updatedAt.toIso8601String(),
      ];
      buffer.writeln(cols.map(ExportService.escapeCsvCell).join(','));
    }
    return buffer.toString();
  }
}

class BuildMovementsCsvUseCase {
  const BuildMovementsCsvUseCase();

  String call(List<StockMovement> movements) {
    final StringBuffer buffer = StringBuffer();
    buffer.writeln(
      'Timestamp,SKU,Product,Type,Quantity Delta,Previous Qty,New Qty,Unit Price,Total Value,Reference,Note',
    );
    for (final StockMovement m in movements) {
      final List<String> cols = <String>[
        m.createdAt.toIso8601String(),
        m.productSku,
        m.productName,
        m.type.label,
        m.quantityDelta.toString(),
        m.previousQuantity.toString(),
        m.newQuantity.toString(),
        m.unitPrice.toStringAsFixed(2),
        m.totalValue.toStringAsFixed(2),
        m.reference,
        m.note,
      ];
      buffer.writeln(cols.map(ExportService.escapeCsvCell).join(','));
    }
    return buffer.toString();
  }
}

class ExportBackupJsonUseCase {
  const ExportBackupJsonUseCase(this._repository);
  final InventoryRepository _repository;

  Future<String> call() => _repository.exportBackupJson();
}

class ImportBackupJsonUseCase {
  const ImportBackupJsonUseCase(this._repository);
  final InventoryRepository _repository;

  Future<void> call(String jsonString) =>
      _repository.importBackupJson(jsonString);
}

class LoadStarterCatalogUseCase {
  const LoadStarterCatalogUseCase(this._repository);
  final InventoryRepository _repository;

  Future<void> call() => _repository.loadStarterCatalog();
}

class ClearAllDataUseCase {
  const ClearAllDataUseCase(this._repository);
  final InventoryRepository _repository;

  Future<void> call() => _repository.clearAllData();
}
