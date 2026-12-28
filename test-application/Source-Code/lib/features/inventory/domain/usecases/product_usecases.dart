import '../../../../core/constants/app_enums.dart';
import '../../../../core/errors/exceptions.dart';
import '../entities/product.dart';
import '../repositories/inventory_repository.dart';

class GetProductsUseCase {
  const GetProductsUseCase(this._repository);
  final InventoryRepository _repository;

  Future<List<Product>> call() => _repository.getProducts();
}

class CreateProductUseCase {
  const CreateProductUseCase(this._repository);
  final InventoryRepository _repository;

  Future<Product> call(Product product, {bool recordInitialMovement = true}) {
    if (product.name.trim().isEmpty) {
      throw const ValidationException('Product name is required.');
    }
    if (product.sku.trim().isEmpty) {
      throw const ValidationException('SKU is required.');
    }
    if (product.costPrice < 0 || product.sellingPrice < 0) {
      throw const ValidationException('Prices cannot be negative.');
    }
    if (product.quantity < 0 || product.reorderPoint < 0) {
      throw const ValidationException('Quantities cannot be negative.');
    }
    return _repository.createProduct(
      product,
      recordInitialMovement: recordInitialMovement,
    );
  }
}

class UpdateProductUseCase {
  const UpdateProductUseCase(this._repository);
  final InventoryRepository _repository;

  Future<Product> call(Product product) {
    if (product.name.trim().isEmpty) {
      throw const ValidationException('Product name is required.');
    }
    if (product.sku.trim().isEmpty) {
      throw const ValidationException('SKU is required.');
    }
    if (product.costPrice < 0 || product.sellingPrice < 0) {
      throw const ValidationException('Prices cannot be negative.');
    }
    if (product.reorderPoint < 0) {
      throw const ValidationException('Reorder point cannot be negative.');
    }
    return _repository.updateProduct(product);
  }
}

class DeleteProductUseCase {
  const DeleteProductUseCase(this._repository);
  final InventoryRepository _repository;

  Future<void> call(String id) => _repository.deleteProduct(id);
}

class FilterProductsUseCase {
  const FilterProductsUseCase();

  List<Product> call({
    required List<Product> products,
    String query = '',
    String? categoryId,
    StockStatus? status,
    ProductSortOption sortBy = ProductSortOption.updatedDesc,
    Map<String, String> supplierNames = const <String, String>{},
  }) {
    final String normalizedQuery = query.trim().toLowerCase();

    final List<Product> filtered = products.where((Product p) {
      if (categoryId != null && p.categoryId != categoryId) return false;
      if (status != null && p.status != status) return false;
      if (normalizedQuery.isNotEmpty) {
        final String supplier =
            (p.supplierId != null ? supplierNames[p.supplierId!] : null) ?? '';
        final bool match = p.name.toLowerCase().contains(normalizedQuery) ||
            p.sku.toLowerCase().contains(normalizedQuery) ||
            p.barcode.toLowerCase().contains(normalizedQuery) ||
            p.location.toLowerCase().contains(normalizedQuery) ||
            supplier.toLowerCase().contains(normalizedQuery);
        if (!match) return false;
      }
      return true;
    }).toList();

    filtered.sort((Product a, Product b) {
      switch (sortBy) {
        case ProductSortOption.updatedDesc:
          return b.updatedAt.compareTo(a.updatedAt);
        case ProductSortOption.nameAsc:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case ProductSortOption.nameDesc:
          return b.name.toLowerCase().compareTo(a.name.toLowerCase());
        case ProductSortOption.quantityAsc:
          return a.quantity.compareTo(b.quantity);
        case ProductSortOption.quantityDesc:
          return b.quantity.compareTo(a.quantity);
        case ProductSortOption.valueDesc:
          return b.retailValue.compareTo(a.retailValue);
        case ProductSortOption.priceDesc:
          return b.sellingPrice.compareTo(a.sellingPrice);
      }
    });

    return filtered;
  }
}
