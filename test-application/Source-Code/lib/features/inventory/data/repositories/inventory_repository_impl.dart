import 'dart:convert';

import '../../../../core/constants/app_enums.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_local_datasource.dart';
import '../datasources/seed_catalog.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/supplier_model.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._localDataSource);

  final InventoryLocalDataSource _localDataSource;

  @override
  Future<List<Product>> getProducts() => _localDataSource.getProducts();

  @override
  Future<Product> createProduct(
    Product product, {
    bool recordInitialMovement = true,
  }) =>
      _localDataSource.createProduct(
        ProductModel.fromEntity(product),
        recordInitialMovement: recordInitialMovement,
      );

  @override
  Future<Product> updateProduct(Product product) =>
      _localDataSource.updateProduct(ProductModel.fromEntity(product));

  @override
  Future<void> deleteProduct(String id) => _localDataSource.deleteProduct(id);

  @override
  Future<List<Category>> getCategories() => _localDataSource.getCategories();

  @override
  Future<Category> saveCategory(Category category) =>
      _localDataSource.saveCategory(CategoryModel.fromEntity(category));

  @override
  Future<void> deleteCategory(String id) => _localDataSource.deleteCategory(id);

  @override
  Future<List<Supplier>> getSuppliers() => _localDataSource.getSuppliers();

  @override
  Future<Supplier> saveSupplier(Supplier supplier) =>
      _localDataSource.saveSupplier(SupplierModel.fromEntity(supplier));

  @override
  Future<void> deleteSupplier(String id) => _localDataSource.deleteSupplier(id);

  @override
  Future<List<StockMovement>> getMovements({String? productId, int? limit}) =>
      _localDataSource.getMovements(productId: productId, limit: limit);

  @override
  Future<StockMovement> recordMovement({
    required String productId,
    required MovementType type,
    required int quantity,
    double? unitPrice,
    String reference = '',
    String note = '',
  }) =>
      _localDataSource.recordMovement(
        productId: productId,
        type: type,
        quantity: quantity,
        unitPrice: unitPrice,
        reference: reference,
        note: note,
      );

  @override
  Future<String> exportBackupJson() async {
    final Map<String, dynamic> snapshot =
        await _localDataSource.exportSnapshot();
    const JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(snapshot);
  }

  @override
  Future<void> importBackupJson(String jsonString) async {
    final dynamic decoded;
    try {
      decoded = jsonDecode(jsonString);
    } on FormatException {
      throw const ValidationException('Invalid JSON backup format.');
    }
    if (decoded is! Map<String, dynamic> || !decoded.containsKey('products')) {
      throw const ValidationException(
        'Backup file does not match the Stocka schema.',
      );
    }
    await _localDataSource.importSnapshot(decoded);
  }

  @override
  Future<void> loadStarterCatalog() async {
    await _localDataSource.importSnapshot(SeedCatalog.buildSnapshot());
  }

  @override
  Future<void> clearAllData() => _localDataSource.clearAllData();
}
