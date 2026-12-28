enum StockStatus {
  inStock,
  lowStock,
  outOfStock;

  String get label {
    switch (this) {
      case StockStatus.inStock:
        return 'In Stock';
      case StockStatus.lowStock:
        return 'Low Stock';
      case StockStatus.outOfStock:
        return 'Out of Stock';
    }
  }
}

enum MovementType {
  stockIn,
  stockOut,
  sale,
  customerReturn,
  adjustment;

  String get dbValue => name;

  String get label {
    switch (this) {
      case MovementType.stockIn:
        return 'Stock In';
      case MovementType.stockOut:
        return 'Stock Out';
      case MovementType.sale:
        return 'Sale';
      case MovementType.customerReturn:
        return 'Return';
      case MovementType.adjustment:
        return 'Adjustment';
    }
  }

  /// Whether this movement type adds stock (+1), removes stock (-1),
  /// or allows a signed delta (0, set exact quantity via signed adjustment).
  int get direction {
    switch (this) {
      case MovementType.stockIn:
      case MovementType.customerReturn:
        return 1;
      case MovementType.stockOut:
      case MovementType.sale:
        return -1;
      case MovementType.adjustment:
        return 0;
    }
  }

  static MovementType fromDbValue(String value) {
    return MovementType.values.firstWhere(
      (MovementType e) => e.name == value,
      orElse: () => MovementType.adjustment,
    );
  }
}

enum ProductSortOption {
  updatedDesc,
  nameAsc,
  nameDesc,
  quantityAsc,
  quantityDesc,
  valueDesc,
  priceDesc;

  String get label {
    switch (this) {
      case ProductSortOption.updatedDesc:
        return 'Recently updated';
      case ProductSortOption.nameAsc:
        return 'Name (A–Z)';
      case ProductSortOption.nameDesc:
        return 'Name (Z–A)';
      case ProductSortOption.quantityAsc:
        return 'Stock (Low–High)';
      case ProductSortOption.quantityDesc:
        return 'Stock (High–Low)';
      case ProductSortOption.valueDesc:
        return 'Inventory value';
      case ProductSortOption.priceDesc:
        return 'Selling price';
    }
  }
}

enum AppThemeMode {
  system,
  light,
  dark;

  String get label {
    switch (this) {
      case AppThemeMode.system:
        return 'System';
      case AppThemeMode.light:
        return 'Light';
      case AppThemeMode.dark:
        return 'Dark';
    }
  }

  static AppThemeMode fromString(String? value) {
    return AppThemeMode.values.firstWhere(
      (AppThemeMode mode) => mode.name == value,
      orElse: () => AppThemeMode.system,
    );
  }
}
