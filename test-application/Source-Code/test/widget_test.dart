import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocka/app.dart';
import 'package:stocka/core/di/service_locator.dart';
import 'package:stocka/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:stocka/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:stocka/features/auth/presentation/controllers/auth_controller.dart';
import 'package:stocka/features/inventory/data/datasources/prefs_inventory_datasource.dart';
import 'package:stocka/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stocka/features/inventory/domain/usecases/analytics_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/backup_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/category_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/movement_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/product_usecases.dart';
import 'package:stocka/features/inventory/domain/usecases/supplier_usecases.dart';
import 'package:stocka/features/inventory/presentation/controllers/inventory_controller.dart';
import 'package:stocka/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:stocka/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:stocka/features/settings/presentation/controllers/settings_controller.dart';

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
  testWidgets('shows empty state, loads catalog, and switches tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final deps = await _buildTestDeps();
    await tester.pumpWidget(StockaApp(dependencies: deps));
    await tester.pumpAndSettle();

    // Compact layout renders bottom NavigationBar
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Welcome to Stocka'), findsOneWidget);

    // Load optional starter catalog
    await tester.tap(find.text('Load sample inventory'));
    await tester.pumpAndSettle();

    expect(find.text('Total Stock'), findsOneWidget);
    expect(find.text('Available Items'), findsOneWidget);
    expect(find.text('Low Stock'), findsOneWidget);
    expect(find.text('Expired Items'), findsOneWidget);
    expect(find.text('Recent Activities'), findsOneWidget);

    // Navigate to Inventory tab
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    expect(find.text('Mechanical Keyboard 75%'), findsOneWidget);

    // Navigate to Alerts tab
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Stock Alerts'), findsOneWidget);

    // Navigate to Safety Guide tab
    await tester.tap(find.text('Safety Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Safety Checklist'), findsOneWidget);

    // Navigate to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('App Settings & Backup'), findsOneWidget);
  });

  testWidgets('uses NavigationRail on tablet/expanded widths',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final deps = await _buildTestDeps();
    await deps.inventoryController.loadStarterCatalog();
    await tester.pumpWidget(StockaApp(dependencies: deps));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
