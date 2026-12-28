import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.sku,
    super.barcode,
    super.categoryId,
    super.supplierId,
    super.unit,
    required super.costPrice,
    required super.sellingPrice,
    required super.quantity,
    required super.reorderPoint,
    super.expiryDate,
    super.imageData,
    super.location,
    super.description,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ProductModel.fromEntity(Product entity) {
    return ProductModel(
      id: entity.id,
      name: entity.name,
      sku: entity.sku,
      barcode: entity.barcode,
      categoryId: entity.categoryId,
      supplierId: entity.supplierId,
      unit: entity.unit,
      costPrice: entity.costPrice,
      sellingPrice: entity.sellingPrice,
      quantity: entity.quantity,
      reorderPoint: entity.reorderPoint,
      expiryDate: entity.expiryDate,
      imageData: entity.imageData,
      location: entity.location,
      description: entity.description,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    final String? rawExpiry = map['expiry_date'] as String?;
    final String? rawImage = map['image_data'] as String?;
    return ProductModel(
      id: map['id'] as String,
      name: map['name'] as String,
      sku: map['sku'] as String,
      barcode: (map['barcode'] as String?) ?? '',
      categoryId: map['category_id'] as String?,
      supplierId: map['supplier_id'] as String?,
      unit: (map['unit'] as String?) ?? 'pcs',
      costPrice: (map['cost_price'] as num).toDouble(),
      sellingPrice: (map['selling_price'] as num).toDouble(),
      quantity: (map['quantity'] as num).toInt(),
      reorderPoint: (map['reorder_point'] as num).toInt(),
      expiryDate: (rawExpiry != null && rawExpiry.isNotEmpty)
          ? DateTime.tryParse(rawExpiry)
          : null,
      imageData: (rawImage != null && rawImage.isNotEmpty) ? rawImage : null,
      location: (map['location'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'sku': sku,
      'barcode': barcode,
      'category_id': categoryId,
      'supplier_id': supplierId,
      'unit': unit,
      'cost_price': costPrice,
      'selling_price': sellingPrice,
      'quantity': quantity,
      'reorder_point': reorderPoint,
      'expiry_date': expiryDate?.toIso8601String(),
      'image_data': imageData,
      'location': location,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
