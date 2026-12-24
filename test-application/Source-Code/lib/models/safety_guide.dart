import 'package:flutter/material.dart';

/// Phase in which a safety guide or checklist is meant to be used.
enum GuidePhase {
  beforeIncident('Before Incident', Icons.event_available_outlined),
  duringIncident('During Incident', Icons.emergency_outlined);

  const GuidePhase(this.label, this.icon);

  final String label;
  final IconData icon;

  static GuidePhase fromName(String? value) {
    return GuidePhase.values.firstWhere(
      (p) => p.name == value,
      orElse: () => GuidePhase.beforeIncident,
    );
  }
}

/// An actionable, checkable step inside a safety guide.
@immutable
class ChecklistStep {
  const ChecklistStep({
    required this.id,
    required this.text,
    this.isDone = false,
  });

  final String id;
  final String text;
  final bool isDone;

  ChecklistStep copyWith({String? id, String? text, bool? isDone}) {
    return ChecklistStep(
      id: id ?? this.id,
      text: text ?? this.text,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'isDone': isDone,
    };
  }

  factory ChecklistStep.fromJson(Map<String, dynamic> json) {
    return ChecklistStep(
      id: (json['id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      isDone: json['isDone'] == true,
    );
  }
}

/// Practical guidance and interactive response checklist for community teams.
@immutable
class SafetyGuide {
  const SafetyGuide({
    required this.id,
    required this.phase,
    required this.title,
    required this.summary,
    required this.keyTips,
    required this.steps,
  });

  final String id;
  final GuidePhase phase;
  final String title;
  final String summary;
  final List<String> keyTips;
  final List<ChecklistStep> steps;

  int get completedStepsCount => steps.where((s) => s.isDone).length;

  double get progress =>
      steps.isEmpty ? 0.0 : completedStepsCount / steps.length;

  SafetyGuide copyWith({
    String? id,
    GuidePhase? phase,
    String? title,
    String? summary,
    List<String>? keyTips,
    List<ChecklistStep>? steps,
  }) {
    return SafetyGuide(
      id: id ?? this.id,
      phase: phase ?? this.phase,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      keyTips: keyTips ?? this.keyTips,
      steps: steps ?? this.steps,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phase': phase.name,
      'title': title,
      'summary': summary,
      'keyTips': keyTips,
      'steps': steps.map((s) => s.toJson()).toList(),
    };
  }

  factory SafetyGuide.fromJson(Map<String, dynamic> json) {
    final rawTips = (json['keyTips'] as List<dynamic>?) ?? const [];
    final rawSteps = (json['steps'] as List<dynamic>?) ?? const [];
    return SafetyGuide(
      id: (json['id'] ?? '').toString(),
      phase: GuidePhase.fromName(json['phase'] as String?),
      title: (json['title'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      keyTips: rawTips.map((e) => e.toString()).toList(),
      steps: rawSteps
          .whereType<Map<String, dynamic>>()
          .map(ChecklistStep.fromJson)
          .toList(),
    );
  }
}
