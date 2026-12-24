import 'dart:math';

import 'package:flutter/material.dart';

/// Generates and normalizes human-readable organization invitation codes.
class InviteCodeGenerator {
  InviteCodeGenerator._();

  static const String _alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  /// Generates a code formatted as `STK-XXXX-XXXX` avoiding ambiguous chars.
  static String generate({String prefix = 'STK'}) {
    final random = Random.secure();
    String chunk(int length) {
      return List.generate(
        length,
        (_) => _alphabet[random.nextInt(_alphabet.length)],
      ).join();
    }

    return '$prefix-${chunk(4)}-${chunk(4)}';
  }

  /// Normalizes user-entered invitation codes for case-insensitive matching.
  static String normalize(String raw) {
    return raw.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');
  }
}

/// Community organization that groups members under a shareable invite code.
@immutable
class Organization {
  const Organization({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.createdByUserId,
    required this.memberUserIds,
    required this.createdAt,
    this.description = '',
  });

  final String id;
  final String name;
  final String inviteCode;
  final String description;
  final String createdByUserId;
  final List<String> memberUserIds;
  final DateTime createdAt;

  int get memberCount => memberUserIds.length;

  Organization copyWith({
    String? id,
    String? name,
    String? inviteCode,
    String? description,
    String? createdByUserId,
    List<String>? memberUserIds,
    DateTime? createdAt,
  }) {
    return Organization(
      id: id ?? this.id,
      name: name ?? this.name,
      inviteCode: inviteCode ?? this.inviteCode,
      description: description ?? this.description,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      memberUserIds: memberUserIds ?? this.memberUserIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'inviteCode': inviteCode,
      'description': description,
      'createdByUserId': createdByUserId,
      'memberUserIds': memberUserIds,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Organization.fromJson(Map<String, dynamic> json) {
    final rawMembers = (json['memberUserIds'] as List<dynamic>?) ?? const [];
    return Organization(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      inviteCode: InviteCodeGenerator.normalize(
        (json['inviteCode'] ?? '').toString(),
      ),
      description: (json['description'] ?? '').toString(),
      createdByUserId: (json['createdByUserId'] ?? '').toString(),
      memberUserIds: rawMembers.map((e) => e.toString()).toList(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

/// Outcome returned from organization create/join/code operations.
@immutable
class OrganizationResult {
  const OrganizationResult.success(this.organization)
      : isSuccess = true,
        errorMessage = null;

  const OrganizationResult.failure(this.errorMessage)
      : isSuccess = false,
        organization = null;

  final bool isSuccess;
  final String? errorMessage;
  final Organization? organization;
}
