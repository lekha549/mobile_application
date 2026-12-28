import '../../../../core/errors/exceptions.dart';
import '../entities/category.dart';
import '../repositories/inventory_repository.dart';

class GetCategoriesUseCase {
  const GetCategoriesUseCase(this._repository);
  final InventoryRepository _repository;

  Future<List<Category>> call() => _repository.getCategories();
}

class SaveCategoryUseCase {
  const SaveCategoryUseCase(this._repository);
  final InventoryRepository _repository;

  Future<Category> call(Category category) {
    if (category.name.trim().isEmpty) {
      throw const ValidationException('Category name is required.');
    }
    return _repository.saveCategory(category);
  }
}

class DeleteCategoryUseCase {
  const DeleteCategoryUseCase(this._repository);
  final InventoryRepository _repository;

  Future<void> call(String id) => _repository.deleteCategory(id);
}
