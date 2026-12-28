import '../../../../core/errors/exceptions.dart';
import '../entities/supplier.dart';
import '../repositories/inventory_repository.dart';

class GetSuppliersUseCase {
  const GetSuppliersUseCase(this._repository);
  final InventoryRepository _repository;

  Future<List<Supplier>> call() => _repository.getSuppliers();
}

class SaveSupplierUseCase {
  const SaveSupplierUseCase(this._repository);
  final InventoryRepository _repository;

  Future<Supplier> call(Supplier supplier) {
    if (supplier.name.trim().isEmpty) {
      throw const ValidationException('Supplier name is required.');
    }
    if (supplier.leadTimeDays < 0) {
      throw const ValidationException('Lead time cannot be negative.');
    }
    return _repository.saveSupplier(supplier);
  }
}

class DeleteSupplierUseCase {
  const DeleteSupplierUseCase(this._repository);
  final InventoryRepository _repository;

  Future<void> call(String id) => _repository.deleteSupplier(id);
}
