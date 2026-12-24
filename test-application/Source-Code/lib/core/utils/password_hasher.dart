import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Salted SHA-256 password hashing helper for offline local accounts.
class PasswordHasher {
  PasswordHasher._();

  static const int _iterations = 1000;
  static const int _saltByteLength = 16;

  static String generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(
      _saltByteLength,
      (_) => random.nextInt(256),
    );
    return base64UrlEncode(bytes);
  }

  static String hashPassword(String password, String salt) {
    List<int> digestBytes = utf8.encode('$salt:$password');
    for (var i = 0; i < _iterations; i++) {
      digestBytes = sha256.convert(digestBytes).bytes;
    }
    return base64UrlEncode(digestBytes);
  }

  static bool verifyPassword({
    required String password,
    required String salt,
    required String expectedHash,
  }) {
    final actualHash = hashPassword(password, salt);
    return _constantTimeEquals(actualHash, expectedHash);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
