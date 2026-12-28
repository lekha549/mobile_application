import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/inventory/data/datasources/database_helper.dart';
import '../../features/inventory/data/datasources/inventory_local_datasource.dart';
import '../../features/inventory/data/datasources/prefs_inventory_datasource.dart';
import '../../features/inventory/data/datasources/sqflite_inventory_datasource.dart';
import '../../features/inventory/data/repositories/inventory_repository_impl.dart';
import '../../features/inventory/domain/repositories/inventory_repository.dart';
import '../../features/inventory/domain/usecases/analytics_usecases.dart';
import '../../features/inventory/domain/usecases/backup_usecases.dart';
import '../../features/inventory/domain/usecases/category_usecases.dart';
import '../../features/inventory/domain/usecases/movement_usecases.dart';
import '../../features/inventory/domain/usecases/product_usecases.dart';
import '../../features/inventory/domain/usecases/supplier_usecases.dart';
import '../../features/inventory/presentation/controllers/inventory_controller.dart';
import '../../features/settings/data/datasources/settings_local_datasource.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/presentation/controllers/settings_controller.dart';

class AppDependencies {
  const AppDependencies({
    required this.inventoryController,
    required this.settingsController,
    required this.authController,
  });

  final InventoryController inventoryController;
  final SettingsController settingsController;
  final AuthController authController;

  static Future<AppDependencies> bootstrap() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final AuthRepository authRepository =
        AuthRepositoryImpl(AuthLocalDataSource(prefs));
    final AuthController authController = AuthController(authRepository);

    final SettingsRepository settingsRepository =
        SettingsRepositoryImpl(SettingsLocalDataSource(prefs));
    final SettingsController settingsController =
        SettingsController(settingsRepository);

    final InventoryLocalDataSource localDataSource = kIsWeb
        ? PrefsInventoryDataSource(prefs)
        : SqfliteInventoryDataSource(() => DatabaseHelper.instance.database);

    final InventoryRepository inventoryRepository =
        InventoryRepositoryImpl(localDataSource);

    final InventoryController inventoryController = InventoryController(
      getProducts: GetProductsUseCase(inventoryRepository),
      createProduct: CreateProductUseCase(inventoryRepository),
      updateProduct: UpdateProductUseCase(inventoryRepository),
      deleteProduct: DeleteProductUseCase(inventoryRepository),
      filterProducts: const FilterProductsUseCase(),
      getCategories: GetCategoriesUseCase(inventoryRepository),
      saveCategory: SaveCategoryUseCase(inventoryRepository),
      deleteCategory: DeleteCategoryUseCase(inventoryRepository),
      getSuppliers: GetSuppliersUseCase(inventoryRepository),
      saveSupplier: SaveSupplierUseCase(inventoryRepository),
      deleteSupplier: DeleteSupplierUseCase(inventoryRepository),
      getMovements: GetMovementsUseCase(inventoryRepository),
      recordMovement: RecordMovementUseCase(inventoryRepository),
      computeSummary: const ComputeInventorySummaryUseCase(),
      buildInventoryCsv: const BuildInventoryCsvUseCase(),
      buildMovementsCsv: const BuildMovementsCsvUseCase(),
      exportBackupJson: ExportBackupJsonUseCase(inventoryRepository),
      importBackupJson: ImportBackupJsonUseCase(inventoryRepository),
      loadStarterCatalog: LoadStarterCatalogUseCase(inventoryRepository),
      clearAllData: ClearAllDataUseCase(inventoryRepository),
    );

    return AppDependencies(
      inventoryController: inventoryController,
      settingsController: settingsController,
      authController: authController,
    );
  }
}
