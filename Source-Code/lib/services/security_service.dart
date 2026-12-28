import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

class SecurityService {
  static String generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt::$pin::worrywindow');
    return sha256.convert(bytes).toString();
  }

  static bool verifyPin(String pin, String? storedHash, String? salt) {
    if (storedHash == null || salt == null || salt.isEmpty) return false;
    final candidate = hashPin(pin, salt);
    if (candidate.length != storedHash.length) return false;
    var diff = 0;
    for (var i = 0; i < candidate.length; i++) {
      diff |= candidate.codeUnitAt(i) ^ storedHash.codeUnitAt(i);
    }
    return diff == 0;
  }
}
