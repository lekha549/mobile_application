import '../entities/auth_user.dart';

abstract class AuthRepository {
  Future<AuthUser?> getCurrentSession();
  Future<String?> getRememberedEmail();
  Future<bool> hasAnyAccount();

  Future<AuthUser> login({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
    String phoneNumber = '',
    String businessName = '',
    bool rememberMe = true,
  });

  Future<void> resetPassword({
    required String email,
    required String newPassword,
  });

  Future<void> logout();
}
