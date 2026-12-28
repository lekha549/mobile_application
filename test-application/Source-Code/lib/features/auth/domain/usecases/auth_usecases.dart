import '../../../../core/errors/exceptions.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);
  final AuthRepository _repository;

  Future<AuthUser> call({
    required String email,
    required String password,
    required bool rememberMe,
  }) {
    final String normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) {
      throw const ValidationException('Email address is required.');
    }
    if (password.isEmpty) {
      throw const ValidationException('Password is required.');
    }
    return _repository.login(
      email: normalized,
      password: password,
      rememberMe: rememberMe,
    );
  }
}

class RegisterUseCase {
  const RegisterUseCase(this._repository);
  final AuthRepository _repository;

  Future<AuthUser> call({
    required String fullName,
    required String email,
    required String password,
    String phoneNumber = '',
    String businessName = '',
    bool rememberMe = true,
  }) {
    if (fullName.trim().isEmpty) {
      throw const ValidationException('Full name is required.');
    }
    final String normalized = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalized)) {
      throw const ValidationException('Enter a valid email address.');
    }
    if (phoneNumber.trim().isNotEmpty) {
      final String digits =
          phoneNumber.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
      if (!RegExp(r'^\d{7,15}$').hasMatch(digits)) {
        throw const ValidationException('Enter a valid phone number.');
      }
    }
    if (password.length < 6) {
      throw const ValidationException('Password must be at least 6 characters.');
    }
    return _repository.register(
      fullName: fullName.trim(),
      email: normalized,
      password: password,
      phoneNumber: phoneNumber.trim(),
      businessName: businessName.trim(),
      rememberMe: rememberMe,
    );
  }
}

class ResetPasswordUseCase {
  const ResetPasswordUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call({
    required String email,
    required String newPassword,
  }) {
    final String normalized = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalized)) {
      throw const ValidationException('Enter a valid email address.');
    }
    if (newPassword.length < 6) {
      throw const ValidationException(
        'New password must be at least 6 characters.',
      );
    }
    return _repository.resetPassword(
      email: normalized,
      newPassword: newPassword,
    );
  }
}

class LogoutUseCase {
  const LogoutUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call() => _repository.logout();
}
