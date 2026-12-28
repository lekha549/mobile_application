import '../../../../core/constants/app_enums.dart';
import '../../domain/entities/stock_movement.dart';

class StockMovementModel extends StockMovement {
  const StockMovementModel({
    required super.id,
    required super.productId,
    required super.productName,
    required super.productSku,
    required super.type,
    required super.quantityDelta,
    required super.previousQuantity,
    required super.newQuantity,
    required super.unitPrice,
    super.reference,
    super.note,
    required super.createdAt,
  });

  factory StockMovementModel.fromEntity(StockMovement entity) {
    return StockMovementModel(
      id: entity.id,
      productId: entity.productId,
      productName: entity.productName,
      productSku: entity.productSku,
      type: entity.type,
      quantityDelta: entity.quantityDelta,
      previousQuantity: entity.previousQuantity,
      newQuantity: entity.newQuantity,
      unitPrice: entity.unitPrice,
      reference: entity.reference,
      note: entity.note,
      createdAt: entity.createdAt,
    );
  }

  factory StockMovementModel.fromMap(Map<String, dynamic> map) {
    return StockMovementModel(
      id: map['id'] as String,
      productId: map['product_id'] as String,
      productName: map['product_name'] as String,
      productSku: map['product_sku'] as String,
      type: MovementType.fromDbValue(map['type'] as String),
      quantityDelta: (map['quantity_delta'] as num).toInt(),
      previousQuantity: (map['previous_quantity'] as num).toInt(),
      newQuantity: (map['new_quantity'] as num).toInt(),
      unitPrice: (map['unit_price'] as num).toDouble(),
      reference: (map['reference'] as String?) ?? '',
      note: (map['note'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'product_sku': productSku,
      'type': type.dbValue,
      'quantity_delta': quantityDelta,
      'previous_quantity': previousQuantity,
      'new_quantity': newQuantity,
      'unit_price': unitPrice,
      'reference': reference,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
