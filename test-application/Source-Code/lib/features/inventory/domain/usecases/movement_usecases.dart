import '../../../../core/constants/app_enums.dart';
import '../../../../core/errors/exceptions.dart';
import '../entities/stock_movement.dart';
import '../repositories/inventory_repository.dart';

class GetMovementsUseCase {
  const GetMovementsUseCase(this._repository);
  final InventoryRepository _repository;

  Future<List<StockMovement>> call({String? productId, int? limit}) =>
      _repository.getMovements(productId: productId, limit: limit);
}

class RecordMovementUseCase {
  const RecordMovementUseCase(this._repository);
  final InventoryRepository _repository;

  Future<StockMovement> call({
    required String productId,
    required MovementType type,
    required int quantity,
    double? unitPrice,
    String reference = '',
    String note = '',
  }) {
    if (type != MovementType.adjustment && quantity <= 0) {
      throw const ValidationException('Quantity must be greater than zero.');
    }
    if (type == MovementType.adjustment && quantity < 0) {
      throw const ValidationException('Adjusted stock cannot be negative.');
    }
    return _repository.recordMovement(
      productId: productId,
      type: type,
      quantity: quantity,
      unitPrice: unitPrice,
      reference: reference,
      note: note,
    );
  }
}
