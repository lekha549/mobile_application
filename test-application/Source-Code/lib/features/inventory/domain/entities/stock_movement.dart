import '../../../../core/constants/app_enums.dart';

class StockMovement {
  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productSku,
    required this.type,
    required this.quantityDelta,
    required this.previousQuantity,
    required this.newQuantity,
    required this.unitPrice,
    this.reference = '',
    this.note = '',
    required this.createdAt,
  });

  final String id;
  final String productId;
  final String productName;
  final String productSku;
  final MovementType type;
  final int quantityDelta;
  final int previousQuantity;
  final int newQuantity;
  final double unitPrice;
  final String reference;
  final String note;
  final DateTime createdAt;

  double get totalValue => unitPrice * quantityDelta.abs();
}
