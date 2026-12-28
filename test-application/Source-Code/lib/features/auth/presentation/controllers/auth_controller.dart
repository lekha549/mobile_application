import 'package:flutter/foundation.dart';

import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository)
      : _login = LoginUseCase(_repository),
        _register = RegisterUseCase(_repository),
        _resetPassword = ResetPasswordUseCase(_repository),
        _logout = LogoutUseCase(_repository);

  final AuthRepository _repository;
  final LoginUseCase _login;
  final RegisterUseCase _register;
  final ResetPasswordUseCase _resetPassword;
  final LogoutUseCase _logout;

  AuthUser? _currentUser;
  String? _rememberedEmail;
  bool _hasAccounts = false;
  bool _isBusy = false;

  AuthUser? get currentUser => _currentUser;
  String? get rememberedEmail => _rememberedEmail;
  bool get hasAccounts => _hasAccounts;
  bool get isAuthenticated => _currentUser != null;
  bool get isBusy => _isBusy;

  Future<void> loadSession() async {
    _currentUser = await _repository.getCurrentSession();
    _rememberedEmail = await _repository.getRememberedEmail();
    _hasAccounts = await _repository.hasAnyAccount();
    notifyListeners();
  }

  Future<AuthUser> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _isBusy = true;
    notifyListeners();
    try {
      final AuthUser user = await _login(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      _currentUser = user;
      _rememberedEmail = rememberMe ? user.email : null;
      _hasAccounts = true;
      return user;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
    String phoneNumber = '',
    String businessName = '',
    bool rememberMe = true,
  }) async {
    _isBusy = true;
    notifyListeners();
    try {
      final AuthUser user = await _register(
        fullName: fullName,
        email: email,
        password: password,
        phoneNumber: phoneNumber,
        businessName: businessName,
        rememberMe: rememberMe,
      );
      _currentUser = user;
      _rememberedEmail = rememberMe ? user.email : null;
      _hasAccounts = true;
      return user;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    _isBusy = true;
    notifyListeners();
    try {
      await _resetPassword(email: email, newPassword: newPassword);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _logout();
    _currentUser = null;
    _rememberedEmail = await _repository.getRememberedEmail();
    notifyListeners();
  }
}
