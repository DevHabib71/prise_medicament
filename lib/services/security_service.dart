import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

import '../data/secure_storage.dart';

const _pinKey = 'pin';

String _hash(({String pin, String salt}) input) {
  final hmac = Hmac(sha256, utf8.encode(input.pin));
  var digest = hmac.convert(utf8.encode(input.salt));
  for (var i = 0; i < 20000; i++) {
    digest = hmac.convert(digest.bytes);
  }
  return digest.toString();
}

/// Code PIN (empreinte salée dans le coffre du système) et biométrie.
class SecurityService {
  final _auth = LocalAuthentication();

  Future<bool> hasPin() async => await secureStorage.read(key: _pinKey) != null;

  Future<void> setPin(String pin) async {
    final random = Random.secure();
    final salt = base64UrlEncode(List.generate(16, (_) => random.nextInt(256)));
    final hash = await compute(_hash, (pin: pin, salt: salt));
    await secureStorage.write(key: _pinKey, value: '$salt:$hash');
  }

  Future<bool> checkPin(String pin) async {
    final stored = await secureStorage.read(key: _pinKey);
    if (stored == null) return true;
    final parts = stored.split(':');
    return await compute(_hash, (pin: pin, salt: parts[0])) == parts[1];
  }

  Future<void> removePin() => secureStorage.delete(key: _pinKey);

  Future<bool> canUseBiometrics() async {
    try {
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
      );
    } catch (_) {
      return false;
    }
  }
}
