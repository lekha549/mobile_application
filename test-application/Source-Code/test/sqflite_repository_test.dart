import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:stocka/core/constants/app_enums.dart';
import 'package:stocka/core/errors/exceptions.dart';
import 'package:stocka/features/inventory/data/datasources/database_helper.dart';
import 'package:stocka/features/inventory/data/datasources/sqflite_inventory_datasource.dart';
import 'package:stocka/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stocka/features/inventory/domain/entities/category.dart';
import 'package:stocka/features/inventory/domain/entities/product.dart';
import 'package:stocka/features/inventory/domain/entities/supplier.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late InventoryRepositoryImpl repo;

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (Database database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: DatabaseHelper.createSchema,
      ),
    );
    repo = InventoryRepositoryImpl(
      SqfliteInventoryDataSource(() async => db),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('persists category, supplier, product, and opening movement atomically',
      () async {
    final DateTime now = DateTime.now();
    await repo.saveCategory(
      Category(
        id: 'cat_1',
        name: 'Hardware',
        colorValue: 0xFF0F766E,
        createdAt: now,
      ),
    );
    await repo.saveSupplier(
      Supplier(
        id: 'sup_1',
        name: 'Metro Supply',
        createdAt: now,
      ),
    );
    await repo.createProduct(
      Product(
        id: 'prd_1',
        name: 'Barcode Scanner',
        sku: 'HW-SC-01',
        categoryId: 'cat_1',
        supplierId: 'sup_1',
        costPrice: 30,
        sellingPrice: 65,
        quantity: 10,
        reorderPoint: 4,
        expiryDate: DateTime(2027, 6, 30),
        imageData: 'data:image/jpeg;base64,/9j/4AAQSkZJRg==',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final products = await repo.getProducts();
    final movements = await repo.getMovements(productId: 'prd_1');

    expect(products.length, 1);
    expect(products.first.quantity, 10);
    expect(products.first.expiryDate, DateTime(2027, 6, 30));
    expect(products.first.imageData, 'data:image/jpeg;base64,/9j/4AAQSkZJRg==');
    expect(movements.length, 1);
    expect(movements.first.quantityDelta, 10);
    expect(movements.first.reference, 'OPENING');
  });

  test('rejects duplicate SKU case-insensitively', () async {
    final DateTime now = DateTime.now();
    final Product p = Product(
      id: 'prd_1',
      name: 'Item A',
      sku: 'SKU-100',
      costPrice: 5,
      sellingPrice: 10,
      quantity: 2,
      reorderPoint: 1,
      createdAt: now,
      updatedAt: now,
    );
    await repo.createProduct(p);

    expect(
      () => repo.createProduct(p.copyWith(id: 'prd_2', sku: 'sku-100')),
      throwsA(isA<DuplicateEntryException>()),
    );
  });

  test('records stock movements atomically and guards against negative stock',
      () async {
    final DateTime now = DateTime.now();
    await repo.createProduct(
      Product(
        id: 'prd_1',
        name: 'Label Roll',
        sku: 'LBL-01',
        costPrice: 2,
        sellingPrice: 6,
        quantity: 10,
        reorderPoint: 5,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final sale = await repo.recordMovement(
      productId: 'prd_1',
      type: MovementType.sale,
      quantity: 4,
      reference: 'INV-10',
    );
    expect(sale.previousQuantity, 10);
    expect(sale.newQuantity, 6);
    expect(sale.quantityDelta, -4);
    expect(sale.unitPrice, 6);

    expect(
      () => repo.recordMovement(
        productId: 'prd_1',
        type: MovementType.stockOut,
        quantity: 99,
      ),
      throwsA(isA<InsufficientStockException>()),
    );

    final adjust = await repo.recordMovement(
      productId: 'prd_1',
      type: MovementType.adjustment,
      quantity: 12,
      note: 'Physical recount',
    );
    expect(adjust.previousQuantity, 6);
    expect(adjust.newQuantity, 12);
    expect(adjust.quantityDelta, 6);

    final products = await repo.getProducts();
    expect(products.first.quantity, 12);
  });

  test('sets category_id to NULL when category is deleted', () async {
    final DateTime now = DateTime.now();
    await repo.saveCategory(
      Category(
        id: 'cat_1',
        name: 'Temp',
        colorValue: 0xFF2563EB,
        createdAt: now,
      ),
    );
    await repo.createProduct(
      Product(
        id: 'prd_1',
        name: 'Widget',
        sku: 'WD-1',
        categoryId: 'cat_1',
        costPrice: 1,
        sellingPrice: 2,
        quantity: 5,
        reorderPoint: 2,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await repo.deleteCategory('cat_1');
    final products = await repo.getProducts();
    expect(products.length, 1);
    expect(products.first.categoryId, isNull);
  });

  test('exports and restores full JSON backup', () async {
    await repo.loadStarterCatalog();
    final String backup = await repo.exportBackupJson();
    final int initialProducts = (await repo.getProducts()).length;
    final int initialMovements = (await repo.getMovements()).length;

    await repo.clearAllData();
    expect(await repo.getProducts(), isEmpty);

    await repo.importBackupJson(backup);
    expect((await repo.getProducts()).length, initialProducts);
    expect((await repo.getMovements()).length, initialMovements);
  });
}
