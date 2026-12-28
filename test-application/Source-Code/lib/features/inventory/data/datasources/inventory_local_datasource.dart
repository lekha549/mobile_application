import '../../../../core/constants/app_enums.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/stock_movement_model.dart';
import '../models/supplier_model.dart';

abstract class InventoryLocalDataSource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> createProduct(
    ProductModel product, {
    bool recordInitialMovement = true,
  });
  Future<ProductModel> updateProduct(ProductModel product);
  Future<void> deleteProduct(String id);

  Future<List<CategoryModel>> getCategories();
  Future<CategoryModel> saveCategory(CategoryModel category);
  Future<void> deleteCategory(String id);

  Future<List<SupplierModel>> getSuppliers();
  Future<SupplierModel> saveSupplier(SupplierModel supplier);
  Future<void> deleteSupplier(String id);

  Future<List<StockMovementModel>> getMovements({
    String? productId,
    int? limit,
  });
  Future<StockMovementModel> recordMovement({
    required String productId,
    required MovementType type,
    required int quantity,
    double? unitPrice,
    String reference = '',
    String note = '',
  });

  Future<Map<String, dynamic>> exportSnapshot();
  Future<void> importSnapshot(Map<String, dynamic> snapshot);
  Future<void> clearAllData();
}
