import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocka/app.dart';
import 'package:stocka/core/constants/app_constants.dart';
import 'package:stocka/core/di/service_locator.dart';
import 'package:stocka/core/widgets/stocka_logo_mark.dart';
import 'package:stocka/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:stocka/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:stocka/features/auth/presentation/controllers/auth_controller.dart';
import 'package:stocka/features/auth/presentation/pages/login_page.dart';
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
import 'package:stocka/features/splash/presentation/pages/splash_page.dart';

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
  testWidgets('renders Stocka splash screen then transitions to app shell',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      StockaLaunchApp(
        bootstrapTask: _buildTestDeps,
        minSplashDuration: const Duration(milliseconds: 300),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.byType(StockaLogoMark), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appTagline), findsOneWidget);

    await tester.pumpAndSettle(const Duration(milliseconds: 800));

    expect(find.byType(SplashPage), findsNothing);
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
