import 'package:flutter/foundation.dart' hide Category;

import '../../../../core/constants/app_enums.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/inventory_summary.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/usecases/analytics_usecases.dart';
import '../../domain/usecases/backup_usecases.dart';
import '../../domain/usecases/category_usecases.dart';
import '../../domain/usecases/movement_usecases.dart';
import '../../domain/usecases/product_usecases.dart';
import '../../domain/usecases/supplier_usecases.dart';

class InventoryController extends ChangeNotifier {
  InventoryController({
    required GetProductsUseCase getProducts,
    required CreateProductUseCase createProduct,
    required UpdateProductUseCase updateProduct,
    required DeleteProductUseCase deleteProduct,
    required FilterProductsUseCase filterProducts,
    required GetCategoriesUseCase getCategories,
    required SaveCategoryUseCase saveCategory,
    required DeleteCategoryUseCase deleteCategory,
    required GetSuppliersUseCase getSuppliers,
    required SaveSupplierUseCase saveSupplier,
    required DeleteSupplierUseCase deleteSupplier,
    required GetMovementsUseCase getMovements,
    required RecordMovementUseCase recordMovement,
    required ComputeInventorySummaryUseCase computeSummary,
    required BuildInventoryCsvUseCase buildInventoryCsv,
    required BuildMovementsCsvUseCase buildMovementsCsv,
    required ExportBackupJsonUseCase exportBackupJson,
    required ImportBackupJsonUseCase importBackupJson,
    required LoadStarterCatalogUseCase loadStarterCatalog,
    required ClearAllDataUseCase clearAllData,
  })  : _getProducts = getProducts,
        _createProduct = createProduct,
        _updateProduct = updateProduct,
        _deleteProduct = deleteProduct,
        _filterProducts = filterProducts,
        _getCategories = getCategories,
        _saveCategory = saveCategory,
        _deleteCategory = deleteCategory,
        _getSuppliers = getSuppliers,
        _saveSupplier = saveSupplier,
        _deleteSupplier = deleteSupplier,
        _getMovements = getMovements,
        _recordMovement = recordMovement,
        _computeSummary = computeSummary,
        _buildInventoryCsv = buildInventoryCsv,
        _buildMovementsCsv = buildMovementsCsv,
        _exportBackupJson = exportBackupJson,
        _importBackupJson = importBackupJson,
        _loadStarterCatalog = loadStarterCatalog,
        _clearAllData = clearAllData;

  final GetProductsUseCase _getProducts;
  final CreateProductUseCase _createProduct;
  final UpdateProductUseCase _updateProduct;
  final DeleteProductUseCase _deleteProduct;
  final FilterProductsUseCase _filterProducts;
  final GetCategoriesUseCase _getCategories;
  final SaveCategoryUseCase _saveCategory;
  final DeleteCategoryUseCase _deleteCategory;
  final GetSuppliersUseCase _getSuppliers;
  final SaveSupplierUseCase _saveSupplier;
  final DeleteSupplierUseCase _deleteSupplier;
  final GetMovementsUseCase _getMovements;
  final RecordMovementUseCase _recordMovement;
  final ComputeInventorySummaryUseCase _computeSummary;
  final BuildInventoryCsvUseCase _buildInventoryCsv;
  final BuildMovementsCsvUseCase _buildMovementsCsv;
  final ExportBackupJsonUseCase _exportBackupJson;
  final ImportBackupJsonUseCase _importBackupJson;
  final LoadStarterCatalogUseCase _loadStarterCatalog;
  final ClearAllDataUseCase _clearAllData;

  List<Product> _products = <Product>[];
  List<Category> _categories = <Category>[];
  List<Supplier> _suppliers = <Supplier>[];
  List<StockMovement> _movements = <StockMovement>[];

  bool _isLoading = false;
  String? _errorMessage;

  // Filter state for Products tab
  String _searchQuery = '';
  String? _selectedCategoryId;
  StockStatus? _selectedStatus;
  ProductSortOption _sortBy = ProductSortOption.updatedDesc;

  // Filter state for Movements tab
  MovementType? _movementTypeFilter;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Product> get products => _products;
  List<Category> get categories => _categories;
  List<Supplier> get suppliers => _suppliers;
  List<StockMovement> get movements => _movements;

  String get searchQuery => _searchQuery;
  String? get selectedCategoryId => _selectedCategoryId;
  StockStatus? get selectedStatus => _selectedStatus;
  ProductSortOption get sortBy => _sortBy;
  MovementType? get movementTypeFilter => _movementTypeFilter;

  bool get hasAnyData =>
      _products.isNotEmpty ||
      _categories.isNotEmpty ||
      _suppliers.isNotEmpty ||
      _movements.isNotEmpty;

  Map<String, Category> get categoryById => <String, Category>{
        for (final Category c in _categories) c.id: c,
      };

  Map<String, Supplier> get supplierById => <String, Supplier>{
        for (final Supplier s in _suppliers) s.id: s,
      };

  Map<String, String> get supplierNames => <String, String>{
        for (final Supplier s in _suppliers) s.id: s.name,
      };

  List<Product> get filteredProducts => _filterProducts(
        products: _products,
        query: _searchQuery,
        categoryId: _selectedCategoryId,
        status: _selectedStatus,
        sortBy: _sortBy,
        supplierNames: supplierNames,
      );

  List<Product> get alertProducts => _products
      .where((Product p) => p.status != StockStatus.inStock)
      .toList()
    ..sort((Product a, Product b) => a.quantity.compareTo(b.quantity));

  List<Product> get expiredProducts => _products
      .where((Product p) => p.isExpired)
      .toList()
    ..sort(
      (Product a, Product b) => a.expiryDate!.compareTo(b.expiryDate!),
    );

  List<Product> get availableProducts => _products
      .where((Product p) => p.isAvailable)
      .toList();

  List<StockMovement> get filteredMovements {
    if (_movementTypeFilter == null) return _movements;
    return _movements
        .where((StockMovement m) => m.type == _movementTypeFilter)
        .toList();
  }

  InventorySummary get summary => _computeSummary(
        products: _products,
        categories: _categories,
        suppliers: _suppliers,
        movements: _movements,
      );

  int productCountForCategory(String categoryId) =>
      _products.where((Product p) => p.categoryId == categoryId).length;

  int productCountForSupplier(String supplierId) =>
      _products.where((Product p) => p.supplierId == supplierId).length;

  Product? findProductById(String id) {
    for (final Product p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<StockMovement> movementsForProduct(String productId) => _movements
      .where((StockMovement m) => m.productId == productId)
      .toList();

  Future<void> loadAll({bool showSpinner = true}) async {
    if (showSpinner) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _getProducts(),
        _getCategories(),
        _getSuppliers(),
        _getMovements(),
      ]);
      _products = results[0] as List<Product>;
      _categories = results[1] as List<Category>;
      _suppliers = results[2] as List<Supplier>;
      _movements = results[3] as List<StockMovement>;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setStatusFilter(StockStatus? status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setSortOption(ProductSortOption sortBy) {
    _sortBy = sortBy;
    notifyListeners();
  }

  void clearProductFilters() {
    _searchQuery = '';
    _selectedCategoryId = null;
    _selectedStatus = null;
    _sortBy = ProductSortOption.updatedDesc;
    notifyListeners();
  }

  void setMovementTypeFilter(MovementType? type) {
    _movementTypeFilter = type;
    notifyListeners();
  }

  Future<Product> createProduct(Product product) async {
    final Product created = await _createProduct(product);
    await loadAll(showSpinner: false);
    return created;
  }

  Future<Product> updateProduct(Product product) async {
    final Product updated = await _updateProduct(product);
    await loadAll(showSpinner: false);
    return updated;
  }

  Future<void> deleteProduct(String id) async {
    await _deleteProduct(id);
    await loadAll(showSpinner: false);
  }

  Future<Category> saveCategory(Category category) async {
    final Category saved = await _saveCategory(category);
    await loadAll(showSpinner: false);
    return saved;
  }

  Future<void> deleteCategory(String id) async {
    if (_selectedCategoryId == id) _selectedCategoryId = null;
    await _deleteCategory(id);
    await loadAll(showSpinner: false);
  }

  Future<Supplier> saveSupplier(Supplier supplier) async {
    final Supplier saved = await _saveSupplier(supplier);
    await loadAll(showSpinner: false);
    return saved;
  }

  Future<void> deleteSupplier(String id) async {
    await _deleteSupplier(id);
    await loadAll(showSpinner: false);
  }

  Future<StockMovement> recordMovement({
    required String productId,
    required MovementType type,
    required int quantity,
    double? unitPrice,
    String reference = '',
    String note = '',
  }) async {
    final StockMovement movement = await _recordMovement(
      productId: productId,
      type: type,
      quantity: quantity,
      unitPrice: unitPrice,
      reference: reference,
      note: note,
    );
    await loadAll(showSpinner: false);
    return movement;
  }

  String generateInventoryCsv() => _buildInventoryCsv(
        products: _products,
        categories: _categories,
        suppliers: _suppliers,
      );

  String generateMovementsCsv() => _buildMovementsCsv(_movements);

  Future<String> exportBackup() => _exportBackupJson();

  Future<void> importBackup(String jsonString) async {
    await _importBackupJson(jsonString);
    await loadAll(showSpinner: false);
  }

  Future<void> loadStarterCatalog() async {
    await _loadStarterCatalog();
    await loadAll(showSpinner: false);
  }

  Future<void> clearAllData() async {
    await _clearAllData();
    clearProductFilters();
    _movementTypeFilter = null;
    await loadAll(showSpinner: false);
  }
}
