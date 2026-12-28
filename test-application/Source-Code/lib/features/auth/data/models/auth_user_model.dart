import '../../domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.phoneNumber,
    super.businessName,
    required super.createdAt,
    required this.salt,
    required this.passwordHash,
  });

  final String salt;
  final String passwordHash;

  factory AuthUserModel.fromMap(Map<String, dynamic> map) {
    return AuthUserModel(
      id: map['id'] as String,
      fullName: (map['fullName'] as String?) ?? '',
      email: map['email'] as String,
      phoneNumber: (map['phoneNumber'] as String?) ?? '',
      businessName: (map['businessName'] as String?) ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
      salt: map['salt'] as String,
      passwordHash: map['passwordHash'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'businessName': businessName,
      'createdAt': createdAt.toIso8601String(),
      'salt': salt,
      'passwordHash': passwordHash,
    };
  }

  AuthUserModel withPassword({
    required String newSalt,
    required String newPasswordHash,
  }) {
    return AuthUserModel(
      id: id,
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      businessName: businessName,
      createdAt: createdAt,
      salt: newSalt,
      passwordHash: newPasswordHash,
    );
  }

  AuthUser toEntity() {
    return AuthUser(
      id: id,
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      businessName: businessName,
      createdAt: createdAt,
    );
  }
}
