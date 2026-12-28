import 'package:sqflite/sqflite.dart';

import '../../../../core/constants/app_enums.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/id_generator.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/stock_movement_model.dart';
import '../models/supplier_model.dart';
import 'inventory_local_datasource.dart';

class SqfliteInventoryDataSource implements InventoryLocalDataSource {
  SqfliteInventoryDataSource(this._getDatabase);

  final Future<Database> Function() _getDatabase;

  @override
  Future<List<ProductModel>> getProducts() async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'products',
      orderBy: 'updated_at DESC',
    );
    return rows.map(ProductModel.fromMap).toList();
  }

  @override
  Future<ProductModel> createProduct(
    ProductModel product, {
    bool recordInitialMovement = true,
  }) async {
    final Database db = await _getDatabase();
    try {
      await db.transaction((Transaction txn) async {
        final List<Map<String, dynamic>> dup = await txn.query(
          'products',
          columns: <String>['id'],
          where: 'LOWER(sku) = ?',
          whereArgs: <Object>[product.sku.trim().toLowerCase()],
          limit: 1,
        );
        if (dup.isNotEmpty) {
          throw DuplicateEntryException(
            'A product with SKU "${product.sku.trim()}" already exists.',
          );
        }

        await txn.insert('products', product.toMap());

        if (recordInitialMovement && product.quantity > 0) {
          final StockMovementModel opening = StockMovementModel(
            id: IdGenerator.next('mov'),
            productId: product.id,
            productName: product.name,
            productSku: product.sku,
            type: MovementType.stockIn,
            quantityDelta: product.quantity,
            previousQuantity: 0,
            newQuantity: product.quantity,
            unitPrice: product.costPrice,
            reference: 'OPENING',
            note: 'Initial stock balance',
            createdAt: product.createdAt,
          );
          await txn.insert('stock_movements', opening.toMap());
        }
      });
      return product;
    } on AppException {
      rethrow;
    } on DatabaseException catch (e) {
      throw StorageException('Failed to create product: $e');
    }
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    final Database db = await _getDatabase();
    try {
      await db.transaction((Transaction txn) async {
        final List<Map<String, dynamic>> dup = await txn.query(
          'products',
          columns: <String>['id'],
          where: 'LOWER(sku) = ? AND id != ?',
          whereArgs: <Object>[product.sku.trim().toLowerCase(), product.id],
          limit: 1,
        );
        if (dup.isNotEmpty) {
          throw DuplicateEntryException(
            'Another product already uses SKU "${product.sku.trim()}".',
          );
        }

        final int updated = await txn.update(
          'products',
          product.toMap(),
          where: 'id = ?',
          whereArgs: <Object>[product.id],
        );
        if (updated == 0) {
          throw const NotFoundException('Product no longer exists.');
        }
      });
      return product;
    } on AppException {
      rethrow;
    } on DatabaseException catch (e) {
      throw StorageException('Failed to update product: $e');
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    final Database db = await _getDatabase();
    await db.transaction((Transaction txn) async {
      await txn.delete(
        'products',
        where: 'id = ?',
        whereArgs: <Object>[id],
      );
    });
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'categories',
      orderBy: 'LOWER(name) ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  @override
  Future<CategoryModel> saveCategory(CategoryModel category) async {
    final Database db = await _getDatabase();
    try {
      final List<Map<String, dynamic>> dup = await db.query(
        'categories',
        columns: <String>['id'],
        where: 'LOWER(name) = ? AND id != ?',
        whereArgs: <Object>[category.name.trim().toLowerCase(), category.id],
        limit: 1,
      );
      if (dup.isNotEmpty) {
        throw DuplicateEntryException(
          'Category "${category.name.trim()}" already exists.',
        );
      }

      await db.insert(
        'categories',
        category.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return category;
    } on AppException {
      rethrow;
    } on DatabaseException catch (e) {
      throw StorageException('Failed to save category: $e');
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    final Database db = await _getDatabase();
    await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
  }

  @override
  Future<List<SupplierModel>> getSuppliers() async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'suppliers',
      orderBy: 'LOWER(name) ASC',
    );
    return rows.map(SupplierModel.fromMap).toList();
  }

  @override
  Future<SupplierModel> saveSupplier(SupplierModel supplier) async {
    final Database db = await _getDatabase();
    try {
      await db.insert(
        'suppliers',
        supplier.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return supplier;
    } on DatabaseException catch (e) {
      throw StorageException('Failed to save supplier: $e');
    }
  }

  @override
  Future<void> deleteSupplier(String id) async {
    final Database db = await _getDatabase();
    await db.delete(
      'suppliers',
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
  }

  @override
  Future<List<StockMovementModel>> getMovements({
    String? productId,
    int? limit,
  }) async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'stock_movements',
      where: productId != null ? 'product_id = ?' : null,
      whereArgs: productId != null ? <Object>[productId] : null,
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(StockMovementModel.fromMap).toList();
  }

  @override
  Future<StockMovementModel> recordMovement({
    required String productId,
    required MovementType type,
    required int quantity,
    double? unitPrice,
    String reference = '',
    String note = '',
  }) async {
    final Database db = await _getDatabase();
    try {
      late final StockMovementModel movement;
      await db.transaction((Transaction txn) async {
        final List<Map<String, dynamic>> rows = await txn.query(
          'products',
          where: 'id = ?',
          whereArgs: <Object>[productId],
          limit: 1,
        );
        if (rows.isEmpty) {
          throw const NotFoundException('Product not found.');
        }

        final ProductModel product = ProductModel.fromMap(rows.first);
        final int previousQty = product.quantity;
        final int newQty;
        final int delta;

        if (type == MovementType.adjustment) {
          newQty = quantity;
          delta = newQty - previousQty;
        } else if (type.direction > 0) {
          delta = quantity;
          newQty = previousQty + quantity;
        } else {
          if (quantity > previousQty) {
            throw InsufficientStockException(
              'Insufficient stock for ${product.name}. Available: $previousQty ${product.unit}.',
            );
          }
          delta = -quantity;
          newQty = previousQty - quantity;
        }

        if (newQty < 0) {
          throw const InsufficientStockException('Stock quantity cannot go below zero.');
        }

        final DateTime now = DateTime.now();
        final double effectivePrice = unitPrice ??
            ((type == MovementType.sale || type == MovementType.customerReturn)
                ? product.sellingPrice
                : product.costPrice);

        await txn.update(
          'products',
          <String, Object?>{
            'quantity': newQty,
            'updated_at': now.toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: <Object>[productId],
        );

        movement = StockMovementModel(
          id: IdGenerator.next('mov'),
          productId: product.id,
          productName: product.name,
          productSku: product.sku,
          type: type,
          quantityDelta: delta,
          previousQuantity: previousQty,
          newQuantity: newQty,
          unitPrice: effectivePrice,
          reference: reference.trim(),
          note: note.trim(),
          createdAt: now,
        );
        await txn.insert('stock_movements', movement.toMap());
      });
      return movement;
    } on AppException {
      rethrow;
    } on DatabaseException catch (e) {
      throw StorageException('Failed to record stock movement: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> exportSnapshot() async {
    final List<CategoryModel> categories = await getCategories();
    final List<SupplierModel> suppliers = await getSuppliers();
    final List<ProductModel> products = await getProducts();
    final List<StockMovementModel> movements = await getMovements();

    return <String, dynamic>{
      'app': 'Stocka',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'categories': categories.map((CategoryModel e) => e.toMap()).toList(),
      'suppliers': suppliers.map((SupplierModel e) => e.toMap()).toList(),
      'products': products.map((ProductModel e) => e.toMap()).toList(),
      'movements': movements.map((StockMovementModel e) => e.toMap()).toList(),
    };
  }

  @override
  Future<void> importSnapshot(Map<String, dynamic> snapshot) async {
    final List<dynamic> rawCategories =
        (snapshot['categories'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> rawSuppliers =
        (snapshot['suppliers'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> rawProducts =
        (snapshot['products'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> rawMovements =
        (snapshot['movements'] as List<dynamic>?) ?? <dynamic>[];

    final List<CategoryModel> categories = rawCategories
        .map((dynamic e) => CategoryModel.fromMap(e as Map<String, dynamic>))
        .toList();
    final List<SupplierModel> suppliers = rawSuppliers
        .map((dynamic e) => SupplierModel.fromMap(e as Map<String, dynamic>))
        .toList();
    final List<ProductModel> products = rawProducts
        .map((dynamic e) => ProductModel.fromMap(e as Map<String, dynamic>))
        .toList();
    final List<StockMovementModel> movements = rawMovements
        .map((dynamic e) =>
            StockMovementModel.fromMap(e as Map<String, dynamic>))
        .toList();

    final Database db = await _getDatabase();
    await db.transaction((Transaction txn) async {
      await txn.delete('stock_movements');
      await txn.delete('products');
      await txn.delete('categories');
      await txn.delete('suppliers');

      for (final CategoryModel c in categories) {
        await txn.insert('categories', c.toMap());
      }
      for (final SupplierModel s in suppliers) {
        await txn.insert('suppliers', s.toMap());
      }
      for (final ProductModel p in products) {
        await txn.insert('products', p.toMap());
      }
      for (final StockMovementModel m in movements) {
        await txn.insert('stock_movements', m.toMap());
      }
    });
  }

  @override
  Future<void> clearAllData() async {
    final Database db = await _getDatabase();
    await db.transaction((Transaction txn) async {
      await txn.delete('stock_movements');
      await txn.delete('products');
      await txn.delete('categories');
      await txn.delete('suppliers');
    });
  }
}
