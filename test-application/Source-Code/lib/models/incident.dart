import 'package:flutter/material.dart';

/// Urgency level for a community emergency incident.
enum IncidentSeverity {
  low('Low', Icons.info_outline),
  moderate('Moderate', Icons.warning_amber_outlined),
  high('High', Icons.priority_high),
  critical('Critical', Icons.emergency_outlined);

  const IncidentSeverity(this.label, this.icon);

  final String label;
  final IconData icon;

  static IncidentSeverity fromName(String? value) {
    return IncidentSeverity.values.firstWhere(
      (s) => s.name == value,
      orElse: () => IncidentSeverity.moderate,
    );
  }
}

/// Lifecycle state of an incident tracked in Stocka.
enum IncidentStatus {
  active('Active'),
  monitoring('Monitoring'),
  resolved('Resolved');

  const IncidentStatus(this.label);

  final String label;

  bool get isActive => this == IncidentStatus.active;

  static IncidentStatus fromName(String? value) {
    return IncidentStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => IncidentStatus.active,
    );
  }
}

/// Community emergency incident record shown on the Home Dashboard.
@immutable
class Incident {
  const Incident({
    required this.id,
    required this.title,
    required this.location,
    required this.severity,
    required this.status,
    required this.notes,
    required this.startedAt,
    this.resolvedAt,
  });

  final String id;
  final String title;
  final String location;
  final IncidentSeverity severity;
  final IncidentStatus status;
  final String notes;
  final DateTime startedAt;
  final DateTime? resolvedAt;

  Incident copyWith({
    String? id,
    String? title,
    String? location,
    IncidentSeverity? severity,
    IncidentStatus? status,
    String? notes,
    DateTime? startedAt,
    DateTime? resolvedAt,
    bool clearResolvedAt = false,
  }) {
    return Incident(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      startedAt: startedAt ?? this.startedAt,
      resolvedAt: clearResolvedAt ? null : (resolvedAt ?? this.resolvedAt),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'severity': severity.name,
      'status': status.name,
      'notes': notes,
      'startedAt': startedAt.toIso8601String(),
      'resolvedAt': resolvedAt?.toIso8601String(),
    };
  }

  factory Incident.fromJson(Map<String, dynamic> json) {
    final rawResolved = json['resolvedAt'] as String?;
    return Incident(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      severity: IncidentSeverity.fromName(json['severity'] as String?),
      status: IncidentStatus.fromName(json['status'] as String?),
      notes: (json['notes'] ?? '').toString(),
      startedAt: DateTime.tryParse((json['startedAt'] ?? '').toString()) ??
          DateTime.now(),
      resolvedAt: rawResolved != null ? DateTime.tryParse(rawResolved) : null,
    );
  }
}
