import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/id_generator.dart';
import '../models/auth_user_model.dart';

class AuthLocalDataSource {
  AuthLocalDataSource(this._prefs);

  final SharedPreferences _prefs;
  static final Random _secureRandom = _createRandom();

  static Random _createRandom() {
    try {
      return Random.secure();
    } catch (_) {
      return Random();
    }
  }

  static String generateSalt() {
    final List<int> bytes =
        List<int>.generate(16, (_) => _secureRandom.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPassword({required String password, required String salt}) {
    final List<int> input = utf8.encode('$salt::$password');
    // Multi-round salted SHA-256 stretching for offline credential protection
    Digest digest = sha256.convert(input);
    for (int i = 0; i < 64; i++) {
      digest = sha256.convert(utf8.encode('${digest.toString()}::$salt'));
    }
    return digest.toString();
  }

  List<AuthUserModel> _readUsers() {
    final String? raw = _prefs.getString(AppConstants.authUsersStorageKey);
    if (raw == null || raw.isEmpty) return <AuthUserModel>[];
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((dynamic e) =>
              AuthUserModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return <AuthUserModel>[];
    }
  }

  Future<void> _writeUsers(List<AuthUserModel> users) async {
    await _prefs.setString(
      AppConstants.authUsersStorageKey,
      jsonEncode(users.map((AuthUserModel u) => u.toMap()).toList()),
    );
  }

  Future<AuthUserModel?> getCurrentSession() async {
    final String? sessionUserId =
        _prefs.getString(AppConstants.authSessionStorageKey);
    if (sessionUserId == null || sessionUserId.isEmpty) return null;

    final List<AuthUserModel> users = _readUsers();
    for (final AuthUserModel u in users) {
      if (u.id == sessionUserId) return u;
    }
    return null;
  }

  Future<String?> getRememberedEmail() async {
    return _prefs.getString(AppConstants.authRememberedEmailKey);
  }

  Future<bool> hasAnyAccount() async {
    return _readUsers().isNotEmpty;
  }

  Future<AuthUserModel> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final List<AuthUserModel> users = _readUsers();
    final String normalized = email.trim().toLowerCase();

    AuthUserModel? matched;
    for (final AuthUserModel u in users) {
      if (u.email.toLowerCase() == normalized) {
        matched = u;
        break;
      }
    }

    if (matched == null) {
      throw const ValidationException(
        'No account found for this email. Create an account first.',
      );
    }

    final String attemptedHash =
        hashPassword(password: password, salt: matched.salt);
    if (attemptedHash != matched.passwordHash) {
      throw const ValidationException(
        'Incorrect password. Please try again or reset it.',
      );
    }

    if (rememberMe) {
      await _prefs.setString(AppConstants.authSessionStorageKey, matched.id);
      await _prefs.setString(AppConstants.authRememberedEmailKey, normalized);
    } else {
      await _prefs.remove(AppConstants.authSessionStorageKey);
      await _prefs.remove(AppConstants.authRememberedEmailKey);
    }

    return matched;
  }

  Future<AuthUserModel> register({
    required String fullName,
    required String email,
    required String password,
    String phoneNumber = '',
    String businessName = '',
    bool rememberMe = true,
  }) async {
    final List<AuthUserModel> users = _readUsers();
    final String normalized = email.trim().toLowerCase();

    final bool exists = users.any(
      (AuthUserModel u) => u.email.toLowerCase() == normalized,
    );
    if (exists) {
      throw const DuplicateEntryException(
        'An account with this email already exists.',
      );
    }

    final String salt = generateSalt();
    final AuthUserModel newUser = AuthUserModel(
      id: IdGenerator.next('usr'),
      fullName: fullName.trim(),
      email: normalized,
      phoneNumber: phoneNumber.trim(),
      businessName: businessName.trim(),
      createdAt: DateTime.now(),
      salt: salt,
      passwordHash: hashPassword(password: password, salt: salt),
    );

    users.add(newUser);
    await _writeUsers(users);

    if (rememberMe) {
      await _prefs.setString(AppConstants.authSessionStorageKey, newUser.id);
      await _prefs.setString(AppConstants.authRememberedEmailKey, normalized);
    } else {
      await _prefs.remove(AppConstants.authSessionStorageKey);
    }

    return newUser;
  }

  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final List<AuthUserModel> users = _readUsers();
    final String normalized = email.trim().toLowerCase();
    final int idx = users.indexWhere(
      (AuthUserModel u) => u.email.toLowerCase() == normalized,
    );
    if (idx < 0) {
      throw const NotFoundException(
        'No account is registered with that email address.',
      );
    }

    final String newSalt = generateSalt();
    users[idx] = users[idx].withPassword(
      newSalt: newSalt,
      newPasswordHash: hashPassword(password: newPassword, salt: newSalt),
    );
    await _writeUsers(users);
  }

  Future<void> logout() async {
    await _prefs.remove(AppConstants.authSessionStorageKey);
  }
}
