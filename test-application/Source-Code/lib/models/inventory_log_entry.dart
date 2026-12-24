import 'package:flutter/material.dart';

/// Type of recorded inventory change.
enum LogActionType {
  added('Added', Icons.add_circle_outline),
  received('Received', Icons.move_to_inbox_outlined),
  restocked('Restocked', Icons.trending_up),
  used('Used', Icons.trending_down),
  moved('Moved', Icons.swap_horiz_outlined),
  edited('Edited', Icons.edit_outlined),
  removed('Removed', Icons.delete_outline);

  const LogActionType(this.label, this.icon);

  final String label;
  final IconData icon;

  static LogActionType fromName(String? value) {
    return LogActionType.values.firstWhere(
      (a) => a.name == value,
      orElse: () => LogActionType.edited,
    );
  }
}

/// Immutable audit log entry for changes made to supply records.
@immutable
class InventoryLogEntry {
  const InventoryLogEntry({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.action,
    required this.delta,
    required this.resultingQuantity,
    required this.note,
    required this.timestamp,
    this.actorName = '',
    this.actorRole = '',
    this.fromLocation = '',
    this.toLocation = '',
  });

  final String id;
  final String itemId;
  final String itemName;
  final LogActionType action;
  final int delta;
  final int resultingQuantity;
  final String note;
  final DateTime timestamp;
  final String actorName;
  final String actorRole;
  final String fromLocation;
  final String toLocation;

  bool get hasLocationChange =>
      fromLocation.trim().isNotEmpty || toLocation.trim().isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemId': itemId,
      'itemName': itemName,
      'action': action.name,
      'delta': delta,
      'resultingQuantity': resultingQuantity,
      'note': note,
      'timestamp': timestamp.toIso8601String(),
      'actorName': actorName,
      'actorRole': actorRole,
      'fromLocation': fromLocation,
      'toLocation': toLocation,
    };
  }

  factory InventoryLogEntry.fromJson(Map<String, dynamic> json) {
    return InventoryLogEntry(
      id: (json['id'] ?? '').toString(),
      itemId: (json['itemId'] ?? '').toString(),
      itemName: (json['itemName'] ?? '').toString(),
      action: LogActionType.fromName(json['action'] as String?),
      delta: (json['delta'] as num?)?.toInt() ?? 0,
      resultingQuantity: (json['resultingQuantity'] as num?)?.toInt() ?? 0,
      note: (json['note'] ?? '').toString(),
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ??
          DateTime.now(),
      actorName: (json['actorName'] ?? '').toString(),
      actorRole: (json['actorRole'] ?? '').toString(),
      fromLocation: (json['fromLocation'] ?? '').toString(),
      toLocation: (json['toLocation'] ?? '').toString(),
    );
  }
}
