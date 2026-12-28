import '../../../../core/constants/app_enums.dart';
import '../entities/category.dart';
import '../entities/product.dart';
import '../entities/stock_movement.dart';
import '../entities/supplier.dart';

abstract class InventoryRepository {
  Future<List<Product>> getProducts();
  Future<Product> createProduct(Product product, {bool recordInitialMovement = true});
  Future<Product> updateProduct(Product product);
  Future<void> deleteProduct(String id);

  Future<List<Category>> getCategories();
  Future<Category> saveCategory(Category category);
  Future<void> deleteCategory(String id);

  Future<List<Supplier>> getSuppliers();
  Future<Supplier> saveSupplier(Supplier supplier);
  Future<void> deleteSupplier(String id);

  Future<List<StockMovement>> getMovements({String? productId, int? limit});
  Future<StockMovement> recordMovement({
    required String productId,
    required MovementType type,
    required int quantity,
    double? unitPrice,
    String reference = '',
    String note = '',
  });

  Future<String> exportBackupJson();
  Future<void> importBackupJson(String jsonString);
  Future<void> loadStarterCatalog();
  Future<void> clearAllData();
}
