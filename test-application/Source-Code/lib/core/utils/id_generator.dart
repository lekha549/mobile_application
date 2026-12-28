import 'dart:math';

class IdGenerator {
  IdGenerator._();

  static final Random _random = Random();

  static String next([String prefix = 'id']) {
    final int micros = DateTime.now().microsecondsSinceEpoch;
    final int salt = _random.nextInt(1 << 20);
    return '${prefix}_${micros.toRadixString(36)}_${salt.toRadixString(36)}';
  }
}
