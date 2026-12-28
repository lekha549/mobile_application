import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/id_generator.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/stock_movement_model.dart';
import '../models/supplier_model.dart';
import 'inventory_local_datasource.dart';

/// Persistent JSON-backed datasource used on Web builds where SQLite is
/// unavailable, preserving full CRUD, movement ledger, and backup parity.
class PrefsInventoryDataSource implements InventoryLocalDataSource {
  PrefsInventoryDataSource(this._prefs);

  final SharedPreferences _prefs;

  Map<String, dynamic> _readStore() {
    final String? raw = _prefs.getString(AppConstants.webStorageKey);
    if (raw == null || raw.isEmpty) {
      return <String, dynamic>{
        'categories': <dynamic>[],
        'suppliers': <dynamic>[],
        'products': <dynamic>[],
        'movements': <dynamic>[],
      };
    }
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _writeStore(Map<String, dynamic> store) async {
    await _prefs.setString(AppConstants.webStorageKey, jsonEncode(store));
  }

  List<Map<String, dynamic>> _list(Map<String, dynamic> store, String key) {
    final List<dynamic> raw = (store[key] as List<dynamic>?) ?? <dynamic>[];
    return raw.map((dynamic e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  @override
  Future<List<ProductModel>> getProducts() async {
    final List<ProductModel> items =
        _list(_readStore(), 'products').map(ProductModel.fromMap).toList();
    items.sort((ProductModel a, ProductModel b) =>
        b.updatedAt.compareTo(a.updatedAt));
    return items;
  }

  @override
  Future<ProductModel> createProduct(
    ProductModel product, {
    bool recordInitialMovement = true,
  }) async {
    final Map<String, dynamic> store = _readStore();
    final List<Map<String, dynamic>> products = _list(store, 'products');
    final bool dup = products.any(
      (Map<String, dynamic> m) =>
          (m['sku'] as String).toLowerCase() ==
          product.sku.trim().toLowerCase(),
    );
    if (dup) {
      throw DuplicateEntryException(
        'A product with SKU "${product.sku.trim()}" already exists.',
      );
    }

    products.add(product.toMap());
    store['products'] = products;

    if (recordInitialMovement && product.quantity > 0) {
      final List<Map<String, dynamic>> movements = _list(store, 'movements');
      movements.add(
        StockMovementModel(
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
        ).toMap(),
      );
      store['movements'] = movements;
    }
    await _writeStore(store);
    return product;
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    final Map<String, dynamic> store = _readStore();
    final List<Map<String, dynamic>> products = _list(store, 'products');
    final bool dup = products.any(
      (Map<String, dynamic> m) =>
          m['id'] != product.id &&
          (m['sku'] as String).toLowerCase() ==
              product.sku.trim().toLowerCase(),
    );
    if (dup) {
      throw DuplicateEntryException(
        'Another product already uses SKU "${product.sku.trim()}".',
      );
    }
    final int idx =
        products.indexWhere((Map<String, dynamic> m) => m['id'] == product.id);
    if (idx < 0) {
      throw const NotFoundException('Product no longer exists.');
    }
    products[idx] = product.toMap();
    store['products'] = products;
    await _writeStore(store);
    return product;
  }

  @override
  Future<void> deleteProduct(String id) async {
    final Map<String, dynamic> store = _readStore();
    final List<Map<String, dynamic>> products = _list(store, 'products')
      ..removeWhere((Map<String, dynamic> m) => m['id'] == id);
    store['products'] = products;
    await _writeStore(store);
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final List<CategoryModel> items =
        _list(_readStore(), 'categories').map(CategoryModel.fromMap).toList();
    items.sort((CategoryModel a, CategoryModel b) =>
        a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return items;
  }

  @override
  Future<CategoryModel> saveCategory(CategoryModel category) async {
    final Map<String, dynamic> store = _readStore();
    final List<Map<String, dynamic>> categories = _list(store, 'categories');
    final bool dup = categories.any(
      (Map<String, dynamic> m) =>
          m['id'] != category.id &&
          (m['name'] as String).toLowerCase() ==
              category.name.trim().toLowerCase(),
    );
    if (dup) {
      throw DuplicateEntryException(
        'Category "${category.name.trim()}" already exists.',
      );
    }
    final int idx = categories
        .indexWhere((Map<String, dynamic> m) => m['id'] == category.id);
    if (idx >= 0) {
      categories[idx] = category.toMap();
    } else {
      categories.add(category.toMap());
    }
    store['categories'] = categories;
    await _writeStore(store);
    return category;
  }

  @override
  Future<void> deleteCategory(String id) async {
    final Map<String, dynamic> store = _readStore();
    final List<Map<String, dynamic>> categories = _list(store, 'categories')
      ..removeWhere((Map<String, dynamic> m) => m['id'] == id);
    final List<Map<String, dynamic>> products =
        _list(store, 'products').map((Map<String, dynamic> m) {
      if (m['category_id'] == id) m['category_id'] = null;
      return m;
    }).toList();
    store['categories'] = categories;
    store['products'] = products;
    await _writeStore(store);
  }

  @override
  Future<List<SupplierModel>> getSuppliers() async {
    final List<SupplierModel> items =
        _list(_readStore(), 'suppliers').map(SupplierModel.fromMap).toList();
    items.sort((SupplierModel a, SupplierModel b) =>
        a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return items;
  }

  @override
  Future<SupplierModel> saveSupplier(SupplierModel supplier) async {
    final Map<String, dynamic> store = _readStore();
    final List<Map<String, dynamic>> suppliers = _list(store, 'suppliers');
    final int idx =
        suppliers.indexWhere((Map<String, dynamic> m) => m['id'] == supplier.id);
    if (idx >= 0) {
      suppliers[idx] = supplier.toMap();
    } else {
      suppliers.add(supplier.toMap());
    }
    store['suppliers'] = suppliers;
    await _writeStore(store);
    return supplier;
  }

  @override
  Future<void> deleteSupplier(String id) async {
    final Map<String, dynamic> store = _readStore();
    final List<Map<String, dynamic>> suppliers = _list(store, 'suppliers')
      ..removeWhere((Map<String, dynamic> m) => m['id'] == id);
    final List<Map<String, dynamic>> products =
        _list(store, 'products').map((Map<String, dynamic> m) {
      if (m['supplier_id'] == id) m['supplier_id'] = null;
      return m;
    }).toList();
    store['suppliers'] = suppliers;
    store['products'] = products;
    await _writeStore(store);
  }

  @override
  Future<List<StockMovementModel>> getMovements({
    String? productId,
    int? limit,
  }) async {
    List<StockMovementModel> items = _list(_readStore(), 'movements')
        .map(StockMovementModel.fromMap)
        .where((StockMovementModel m) =>
            productId == null || m.productId == productId)
        .toList();
    items.sort((StockMovementModel a, StockMovementModel b) =>
        b.createdAt.compareTo(a.createdAt));
    if (limit != null && items.length > limit) {
      items = items.sublist(0, limit);
    }
    return items;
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
    final Map<String, dynamic> store = _readStore();
    final List<Map<String, dynamic>> products = _list(store, 'products');
    final int idx =
        products.indexWhere((Map<String, dynamic> m) => m['id'] == productId);
    if (idx < 0) throw const NotFoundException('Product not found.');

    final ProductModel product = ProductModel.fromMap(products[idx]);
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

    final DateTime now = DateTime.now();
    final double effectivePrice = unitPrice ??
        ((type == MovementType.sale || type == MovementType.customerReturn)
            ? product.sellingPrice
            : product.costPrice);

    products[idx] = ProductModel.fromEntity(
      product.copyWith(quantity: newQty, updatedAt: now),
    ).toMap();

    final StockMovementModel movement = StockMovementModel(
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

    final List<Map<String, dynamic>> movements = _list(store, 'movements')
      ..add(movement.toMap());
    store['products'] = products;
    store['movements'] = movements;
    await _writeStore(store);
    return movement;
  }

  @override
  Future<Map<String, dynamic>> exportSnapshot() async {
    final Map<String, dynamic> store = _readStore();
    return <String, dynamic>{
      'app': 'Stocka',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'categories': store['categories'] ?? <dynamic>[],
      'suppliers': store['suppliers'] ?? <dynamic>[],
      'products': store['products'] ?? <dynamic>[],
      'movements': store['movements'] ?? <dynamic>[],
    };
  }

  @override
  Future<void> importSnapshot(Map<String, dynamic> snapshot) async {
    await _writeStore(<String, dynamic>{
      'categories': snapshot['categories'] ?? <dynamic>[],
      'suppliers': snapshot['suppliers'] ?? <dynamic>[],
      'products': snapshot['products'] ?? <dynamic>[],
      'movements': snapshot['movements'] ?? <dynamic>[],
    });
  }

  @override
  Future<void> clearAllData() async {
    await _prefs.remove(AppConstants.webStorageKey);
  }
}
