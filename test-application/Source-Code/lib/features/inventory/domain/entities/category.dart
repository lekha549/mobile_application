class Category {
  const Category({
    required this.id,
    required this.name,
    required this.colorValue,
    this.imageKey = '',
    this.description = '',
    required this.createdAt,
  });

  final String id;
  final String name;
  final int colorValue;
  final String imageKey;
  final String description;
  final DateTime createdAt;

  Category copyWith({
    String? id,
    String? name,
    int? colorValue,
    String? imageKey,
    String? description,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      imageKey: imageKey ?? this.imageKey,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          colorValue == other.colorValue &&
          imageKey == other.imageKey &&
          description == other.description;

  @override
  int get hashCode =>
      Object.hash(id, name, colorValue, imageKey, description);
}
