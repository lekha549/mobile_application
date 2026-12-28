import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocka/app.dart';
import 'package:stocka/core/di/service_locator.dart';
import 'package:stocka/core/widgets/category_artwork.dart';
import 'package:stocka/core/widgets/product_image_view.dart';
import 'package:stocka/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:stocka/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:stocka/features/auth/presentation/controllers/auth_controller.dart';
import 'package:stocka/features/inventory/data/datasources/prefs_inventory_datasource.dart';
import 'package:stocka/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stocka/features/inventory/domain/entities/product.dart';
import 'package:stocka/features/inventory/domain/usecases/analytics_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/backup_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/category_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/movement_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/product_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/supplier_usecases.dart';
import 'package:stocka/features/inventory/presentation/controllers/inventory_controller.dart';
import 'package:stocka/features/inventory/presentation/widgets/product_grid_card.dart';
import 'package:stocka/features/inventory/presentation/widgets/product_list_tile.dart';
import 'package:stocka/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:stocka/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:stocka/features/settings/presentation/controllers/settings_controller.dart';

// Minimal valid 1x1 transparent PNG
final Uint8List _samplePngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
);

Future<AppDependencies> _buildTestDeps() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final authCtrl = AuthController(
    AuthRepositoryImpl(AuthLocalDataSource(prefs)),
  );
  final repo = InventoryRepositoryImpl(PrefsInventoryDataSource(prefs));
  final settingsCtrl = SettingsController(
    SettingsRepositoryImpl(SettingsLocalDataSource(prefs)),
  );
  final inventoryCtrl = InventoryController(
    getProducts: GetProductsUseCase(repo),
    createProduct: CreateProductUseCase(repo),
    updateProduct: UpdateProductUseCase(repo),
    deleteProduct: DeleteProductUseCase(repo),
    filterProducts: const FilterProductsUseCase(),
    getCategories: GetCategoriesUseCase(repo),
    saveCategory: SaveCategoryUseCase(repo),
    deleteCategory: DeleteCategoryUseCase(repo),
    getSuppliers: GetSuppliersUseCase(repo),
    saveSupplier: SaveSupplierUseCase(repo),
    deleteSupplier: DeleteSupplierUseCase(repo),
    getMovements: GetMovementsUseCase(repo),
    recordMovement: RecordMovementUseCase(repo),
    computeSummary: const ComputeInventorySummaryUseCase(),
    buildInventoryCsv: const BuildInventoryCsvUseCase(),
    buildMovementsCsv: const BuildMovementsCsvUseCase(),
    exportBackupJson: ExportBackupJsonUseCase(repo),
    importBackupJson: ImportBackupJsonUseCase(repo),
    loadStarterCatalog: LoadStarterCatalogUseCase(repo),
    clearAllData: ClearAllDataUseCase(repo),
  );
  await authCtrl.loadSession();
  await settingsCtrl.load();
  await inventoryCtrl.loadAll();
  return AppDependencies(
    inventoryController: inventoryCtrl,
    settingsController: settingsCtrl,
    authController: authCtrl,
  );
}

void main() {
  testWidgets(
      'inventory view displays photos/artwork, names, quantities and stock status',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final AppDependencies deps = await _buildTestDeps();
    await deps.inventoryController.loadStarterCatalog();

    final DateTime now = DateTime.now();
    await deps.inventoryController.createProduct(
      Product(
        id: 'prd_photo_test',
        name: 'Ceramic Pour-Over Kettle',
        sku: 'KIT-KT-001',
        costPrice: 18,
        sellingPrice: 36,
        quantity: 14,
        reorderPoint: 5,
        imageData: ProductImageView.encodeBytes(
          _samplePngBytes,
          mimeType: 'image/png',
        ),
        createdAt: now,
        updatedAt: now.add(const Duration(minutes: 5)),
      ),
    );

    await tester.pumpWidget(StockaApp(dependencies: deps));
    await tester.pumpAndSettle();

    // Navigate to Inventory tab
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    // Header & live status filter counts (8 total: 5 in stock, 2 low, 1 out)
    expect(find.text('Inventory Items'), findsOneWidget);
    expect(find.text('All (8)'), findsOneWidget);
    expect(find.text('In Stock (5)'), findsOneWidget);
    expect(find.text('Low Stock (2)'), findsOneWidget);

    final Finder chipList = find.byWidgetPredicate(
      (Widget w) => w is ListView && w.scrollDirection == Axis.horizontal,
    );
    final Finder chipScrollable = find.descendant(
      of: chipList,
      matching: find.byType(Scrollable),
    );

    // Real photo renders via ProductImageView -> Image.memory
    expect(find.byType(ProductListTile), findsWidgets);
    expect(find.byType(ProductImageView), findsOneWidget);
    expect(find.byType(CategoryArtwork), findsWidgets);

    // Name, quantity, and stock status are displayed
    expect(find.text('Ceramic Pour-Over Kettle'), findsOneWidget);
    expect(find.text('Qty: 14 pcs'), findsOneWidget);
    expect(find.text('In Stock'), findsWidgets);

    // Switch to Grid view and verify cards render cleanly
    await tester.tap(find.byTooltip('Grid view'));
    await tester.pumpAndSettle();

    expect(find.byType(ProductGridCard), findsWidgets);
    expect(find.text('Ceramic Pour-Over Kettle'), findsOneWidget);
    expect(find.text('14 pcs'), findsOneWidget);
    expect(find.byType(ProductImageView), findsOneWidget);

    // Filter by Low Stock
    await tester.ensureVisible(find.text('Low Stock (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Low Stock (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Ergonomic Wireless Mouse'), findsOneWidget);
    expect(find.text('Ceramic Pour-Over Kettle'), findsNothing);
    expect(find.text('Low Stock'), findsWidgets);

    // Filter by Out of Stock
    await tester.scrollUntilVisible(
      find.text('Out of Stock (1)'),
      120,
      scrollable: chipScrollable,
    );
    await tester.ensureVisible(find.text('Out of Stock (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Out of Stock (1)'));
    await tester.pumpAndSettle();
    expect(find.text('USB-C 8-in-1 Dock'), findsOneWidget);
    expect(find.text('0 pcs'), findsOneWidget);
    expect(find.text('Out of Stock'), findsWidgets);
  });

  testWidgets('wide inventory layout defaults to grid and can toggle to list',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final AppDependencies deps = await _buildTestDeps();
    await deps.inventoryController.loadStarterCatalog();

    await tester.pumpWidget(StockaApp(dependencies: deps));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    expect(find.byType(ProductGridCard), findsWidgets);
    expect(find.byType(ProductListTile), findsNothing);

    await tester.tap(find.byTooltip('List view'));
    await tester.pumpAndSettle();

    expect(find.byType(ProductListTile), findsWidgets);
    expect(find.byType(ProductGridCard), findsNothing);
  });
}
