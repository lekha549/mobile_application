import '../../domain/entities/category.dart';

class CategoryModel extends Category {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.colorValue,
    super.imageKey,
    super.description,
    required super.createdAt,
  });

  factory CategoryModel.fromEntity(Category entity) {
    return CategoryModel(
      id: entity.id,
      name: entity.name,
      colorValue: entity.colorValue,
      imageKey: entity.imageKey,
      description: entity.description,
      createdAt: entity.createdAt,
    );
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      colorValue: (map['color_value'] as num).toInt(),
      imageKey: (map['image_key'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'color_value': colorValue,
      'image_key': imageKey,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
