import 'package:flutter/material.dart';

/// Supported Stocka account roles for community emergency readiness.
enum UserRole {
  member(
    label: 'Community Member',
    shortLabel: 'Member',
    description:
        'View supply readiness, check safety guides, and log day-to-day usage.',
    icon: Icons.person_outline,
    requiresOrganization: false,
  ),
  organization(
    label: 'Organization',
    shortLabel: 'Organization',
    description:
        'Maintain shared supply stock, flag shortages, and share status reports.',
    icon: Icons.corporate_fare_outlined,
    requiresOrganization: true,
  ),
  coordinator(
    label: 'Coordinator',
    shortLabel: 'Coordinator',
    description:
        'Oversee readiness across locations, review activity logs, and lead drills.',
    icon: Icons.admin_panel_settings_outlined,
    requiresOrganization: true,
  );

  const UserRole({
    required this.label,
    required this.shortLabel,
    required this.description,
    required this.icon,
    required this.requiresOrganization,
  });

  final String label;
  final String shortLabel;
  final String description;
  final IconData icon;
  final bool requiresOrganization;

  static UserRole fromName(String? value) {
    return UserRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => UserRole.member,
    );
  }
}

/// Offline-first local account stored securely with a salted password hash.
@immutable
class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.organizationName,
    required this.passwordHash,
    required this.passwordSalt,
    required this.createdAt,
    this.organizationId = '',
  });

  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final String organizationId;
  final String organizationName;
  final String passwordHash;
  final String passwordSalt;
  final DateTime createdAt;

  bool get hasOrganization => organizationId.trim().isNotEmpty;

  UserAccount copyWith({
    String? id,
    String? fullName,
    String? email,
    UserRole? role,
    String? organizationId,
    String? organizationName,
    String? passwordHash,
    String? passwordSalt,
    DateTime? createdAt,
  }) {
    return UserAccount(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      organizationId: organizationId ?? this.organizationId,
      organizationName: organizationName ?? this.organizationName,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get displaySubtitle {
    if (organizationName.trim().isNotEmpty) {
      return '${role.label} • ${organizationName.trim()}';
    }
    return role.label;
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'role': role.name,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'passwordHash': passwordHash,
      'passwordSalt': passwordSalt,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: (json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString().trim().toLowerCase(),
      role: UserRole.fromName(json['role'] as String?),
      organizationId: (json['organizationId'] ?? '').toString(),
      organizationName: (json['organizationName'] ?? '').toString(),
      passwordHash: (json['passwordHash'] ?? '').toString(),
      passwordSalt: (json['passwordSalt'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

/// Outcome returned from sign-up and sign-in operations.
@immutable
class AuthResult {
  const AuthResult.success(this.account)
      : isSuccess = true,
        errorMessage = null;

  const AuthResult.failure(this.errorMessage)
      : isSuccess = false,
        account = null;

  final bool isSuccess;
  final String? errorMessage;
  final UserAccount? account;
}
