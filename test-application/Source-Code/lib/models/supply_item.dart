import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';

/// Categories for community emergency supply records.
enum SupplyCategory {
  water('Water', Icons.water_drop_outlined),
  food('Food', Icons.restaurant_outlined),
  medicine('Medicine', Icons.medication_outlined),
  firstAid('First Aid', Icons.medical_services_outlined),
  hygiene('Hygiene', Icons.clean_hands_outlined),
  shelter('Shelter', Icons.night_shelter_outlined),
  equipment('Equipment', Icons.home_repair_service_outlined),
  powerLight('Power & Light', Icons.flashlight_on_outlined),
  tools('Tools', Icons.handyman_outlined),
  other('Other', Icons.category_outlined);

  const SupplyCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static SupplyCategory fromName(String? value) {
    return SupplyCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => SupplyCategory.other,
    );
  }
}

/// Computed health state for a supply item.
enum StockStatus {
  outOfStock('Out of Stock', 0),
  expired('Expired', 1),
  low('Low Stock', 2),
  expiringSoon('Expiring Soon', 3),
  ok('Ready', 4);

  const StockStatus(this.label, this.severityRank);

  final String label;

  /// Lower values represent higher urgency when sorting alerts.
  final int severityRank;

  bool get needsAttention => this != StockStatus.ok;
  bool get isCritical =>
      this == StockStatus.outOfStock || this == StockStatus.expired;
}

/// Sort orders supported on the Inventory screen.
enum InventorySortOption {
  urgency('Urgency', Icons.priority_high),
  nameAsc('Name (A–Z)', Icons.sort_by_alpha),
  quantityAsc('Quantity (Low → High)', Icons.arrow_upward),
  quantityDesc('Quantity (High → Low)', Icons.arrow_downward),
  expirySoonest('Expiry (Soonest)', Icons.schedule),
  recentlyUpdated('Recently Updated', Icons.update);

  const InventorySortOption(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// A single community supply inventory record.
@immutable
class SupplyItem {
  const SupplyItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.minThreshold,
    required this.location,
    required this.notes,
    required this.updatedAt,
    this.storage = '',
    this.expiryDate,
  });

  final String id;
  final String name;
  final SupplyCategory category;
  final int quantity;
  final String unit;
  final int minThreshold;
  final String storage;
  final String location;
  final DateTime? expiryDate;
  final String notes;
  final DateTime updatedAt;

  StockStatus get status => statusAt(DateTime.now());

  /// Computes the highest-priority stock health status at [referenceDate].
  StockStatus statusAt(DateTime referenceDate) {
    if (quantity <= 0) return StockStatus.outOfStock;
    if (expiryDate != null) {
      final days = StockaDateUtils.daysUntil(expiryDate!, from: referenceDate);
      if (days < 0) return StockStatus.expired;
    }
    if (quantity <= minThreshold) return StockStatus.low;
    if (expiryDate != null) {
      final days = StockaDateUtils.daysUntil(expiryDate!, from: referenceDate);
      if (days <= AppConstants.expiringSoonDays) {
        return StockStatus.expiringSoon;
      }
    }
    return StockStatus.ok;
  }

  /// Combined human-readable storage and location label.
  String get fullLocationLabel {
    final parts = <String>[
      if (storage.trim().isNotEmpty) storage.trim(),
      if (location.trim().isNotEmpty) location.trim(),
    ];
    return parts.isEmpty ? 'Not specified' : parts.join(' • ');
  }

  /// Ratio of current quantity relative to target (2× minimum threshold).
  double get fillRatio {
    final target = minThreshold <= 0 ? 1 : minThreshold * 2;
    return (quantity / target).clamp(0.0, 1.0);
  }

  SupplyItem copyWith({
    String? id,
    String? name,
    SupplyCategory? category,
    int? quantity,
    String? unit,
    int? minThreshold,
    String? storage,
    String? location,
    DateTime? expiryDate,
    bool clearExpiryDate = false,
    String? notes,
    DateTime? updatedAt,
  }) {
    return SupplyItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      minThreshold: minThreshold ?? this.minThreshold,
      storage: storage ?? this.storage,
      location: location ?? this.location,
      expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'quantity': quantity,
      'unit': unit,
      'minThreshold': minThreshold,
      'storage': storage,
      'location': location,
      'expiryDate': expiryDate?.toIso8601String(),
      'notes': notes,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory SupplyItem.fromJson(Map<String, dynamic> json) {
    final rawExpiry = json['expiryDate'] as String?;
    return SupplyItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: SupplyCategory.fromName(json['category'] as String?),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unit: (json['unit'] ?? 'units').toString(),
      minThreshold: (json['minThreshold'] as num?)?.toInt() ?? 0,
      storage: (json['storage'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      expiryDate: rawExpiry != null ? DateTime.tryParse(rawExpiry) : null,
      notes: (json['notes'] ?? '').toString(),
      updatedAt: DateTime.tryParse((json['updatedAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
