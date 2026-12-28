import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._localDataSource);

  final AuthLocalDataSource _localDataSource;

  @override
  Future<AuthUser?> getCurrentSession() async {
    final user = await _localDataSource.getCurrentSession();
    return user?.toEntity();
  }

  @override
  Future<String?> getRememberedEmail() => _localDataSource.getRememberedEmail();

  @override
  Future<bool> hasAnyAccount() => _localDataSource.hasAnyAccount();

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final user = await _localDataSource.login(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
    return user.toEntity();
  }

  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
    String phoneNumber = '',
    String businessName = '',
    bool rememberMe = true,
  }) async {
    final user = await _localDataSource.register(
      fullName: fullName,
      email: email,
      password: password,
      phoneNumber: phoneNumber,
      businessName: businessName,
      rememberMe: rememberMe,
    );
    return user.toEntity();
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) =>
      _localDataSource.resetPassword(email: email, newPassword: newPassword);

  @override
  Future<void> logout() => _localDataSource.logout();
}
