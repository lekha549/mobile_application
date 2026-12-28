import '../../../../core/constants/app_enums.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.sku,
    this.barcode = '',
    this.categoryId,
    this.supplierId,
    this.unit = 'pcs',
    required this.costPrice,
    required this.sellingPrice,
    required this.quantity,
    required this.reorderPoint,
    this.expiryDate,
    this.imageData,
    this.location = '',
    this.description = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String sku;
  final String barcode;
  final String? categoryId;
  final String? supplierId;
  final String unit;
  final double costPrice;
  final double sellingPrice;
  final int quantity;
  final int reorderPoint;
  final DateTime? expiryDate;

  /// Persisted product image encoded as a portable `data:image/...;base64,...` URI
  /// so photos survive cache cleanup, Android backups, and Web storage.
  final String? imageData;

  final String location;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  StockStatus get status {
    if (quantity <= 0) return StockStatus.outOfStock;
    if (quantity <= reorderPoint) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  /// True when [expiryDate] is strictly before the start of today.
  bool get isExpired {
    final DateTime? exp = expiryDate;
    if (exp == null) return false;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime expDay = DateTime(exp.year, exp.month, exp.day);
    return expDay.isBefore(today);
  }

  /// True when [expiryDate] is within the next 30 days and not yet expired.
  bool get isExpiringSoon {
    final DateTime? exp = expiryDate;
    if (exp == null || isExpired) return false;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime expDay = DateTime(exp.year, exp.month, exp.day);
    return expDay.difference(today).inDays <= 30;
  }

  /// True when stock is on hand and safe to dispense (not expired).
  bool get isAvailable => quantity > 0 && !isExpired;

  bool get hasImage => imageData != null && imageData!.trim().isNotEmpty;

  double get costValue => costPrice * quantity;
  double get retailValue => sellingPrice * quantity;
  double get potentialProfit => retailValue - costValue;
  double get unitProfit => sellingPrice - costPrice;
  double get marginPercent =>
      sellingPrice <= 0 ? 0 : ((sellingPrice - costPrice) / sellingPrice) * 100;

  Product copyWith({
    String? id,
    String? name,
    String? sku,
    String? barcode,
    String? categoryId,
    bool clearCategory = false,
    String? supplierId,
    bool clearSupplier = false,
    String? unit,
    double? costPrice,
    double? sellingPrice,
    int? quantity,
    int? reorderPoint,
    DateTime? expiryDate,
    bool clearExpiryDate = false,
    String? imageData,
    bool clearImageData = false,
    String? location,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      supplierId: clearSupplier ? null : (supplierId ?? this.supplierId),
      unit: unit ?? this.unit,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      quantity: quantity ?? this.quantity,
      reorderPoint: reorderPoint ?? this.reorderPoint,
      expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
      imageData: clearImageData ? null : (imageData ?? this.imageData),
      location: location ?? this.location,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
