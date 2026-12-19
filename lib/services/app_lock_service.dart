import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

abstract class SecureKVStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterSecureKVStore implements SecureKVStore {
  const FlutterSecureKVStore([this._storage = const FlutterSecureStorage()]);
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class AppLockConfig {
  const AppLockConfig({
    required this.salt,
    required this.hash,
    required this.timeoutMinutes,
    required this.biometricEnabled,
    required this.attempts,
    required this.lockedUntilMs,
  });

  final String salt;
  final String hash;
  final int timeoutMinutes;
  final bool biometricEnabled;
  final int attempts;
  final int lockedUntilMs;

  Map<String, dynamic> toJson() => {
        'salt': salt,
        'hash': hash,
        'timeoutMinutes': timeoutMinutes,
        'biometricEnabled': biometricEnabled,
        'attempts': attempts,
        'lockedUntilMs': lockedUntilMs,
      };

  static AppLockConfig? fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final salt = map['salt'] as String?;
      final hash = map['hash'] as String?;
      if (salt == null || hash == null || salt.isEmpty || hash.isEmpty) {
        return null;
      }
      final t = (map['timeoutMinutes'] as num?)?.toInt() ?? 5;
      return AppLockConfig(
        salt: salt,
        hash: hash,
        timeoutMinutes: [0, 5, 15].contains(t) ? t : 5,
        biometricEnabled: (map['biometricEnabled'] as bool?) ?? false,
        attempts: (map['attempts'] as num?)?.toInt() ?? 0,
        lockedUntilMs: (map['lockedUntilMs'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return null;
    }
  }
}

class AppLockService {
  AppLockService({
    SecureKVStore? store,
    LocalAuthentication? localAuth,
  })  : _store = store ?? const FlutterSecureKVStore(),
        _localAuth = localAuth ?? LocalAuthentication();

  final SecureKVStore _store;
  final LocalAuthentication _localAuth;

  String _key(String accountId) => 'crm_app_lock_$accountId';

  static bool isValidPin(String pin) => RegExp(r'^\d{4,6}$').hasMatch(pin.trim());

  String _randomSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  String _hashPin(String pin, String salt) {
    final digest = sha256.convert(utf8.encode('$salt:${pin.trim()}'));
    return digest.toString();
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  Future<AppLockConfig?> getConfig(String accountId) async {
    return AppLockConfig.fromJsonString(await _store.read(_key(accountId)));
  }

  Future<AppLockConfig> enablePin({
    required String accountId,
    required String pin,
    int timeoutMinutes = 5,
    bool biometricEnabled = false,
  }) async {
    final clean = pin.trim();
    if (!isValidPin(clean)) {
      throw const FormatException('Enter a 4 to 6 digit numeric PIN.');
    }
    final salt = _randomSalt();
    final config = AppLockConfig(
      salt: salt,
      hash: _hashPin(clean, salt),
      timeoutMinutes: [0, 5, 15].contains(timeoutMinutes) ? timeoutMinutes : 5,
      biometricEnabled: biometricEnabled,
      attempts: 0,
      lockedUntilMs: 0,
    );
    await _store.write(_key(accountId), jsonEncode(config.toJson()));
    return config;
  }

  Future<AppLockConfig?> updateOptions({
    required String accountId,
    int? timeoutMinutes,
    bool? biometricEnabled,
  }) async {
    final current = await getConfig(accountId);
    if (current == null) return null;
    final next = AppLockConfig(
      salt: current.salt,
      hash: current.hash,
      timeoutMinutes: timeoutMinutes ?? current.timeoutMinutes,
      biometricEnabled: biometricEnabled ?? current.biometricEnabled,
      attempts: current.attempts,
      lockedUntilMs: current.lockedUntilMs,
    );
    await _store.write(_key(accountId), jsonEncode(next.toJson()));
    return next;
  }

  Future<void> disable(String accountId) => _store.delete(_key(accountId));

  Future<void> verifyPin(String accountId, String pin, {int? nowMs}) async {
    final config = await getConfig(accountId);
    if (config == null) return;
    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    if (config.lockedUntilMs > now) {
      final secs = ((config.lockedUntilMs - now) / 1000).ceil();
      throw FormatException('Too many wrong attempts. Try again in ${secs}s.');
    }

    final candidate = _hashPin(pin, config.salt);
    if (_constantTimeEquals(candidate, config.hash)) {
      final reset = AppLockConfig(
        salt: config.salt,
        hash: config.hash,
        timeoutMinutes: config.timeoutMinutes,
        biometricEnabled: config.biometricEnabled,
        attempts: 0,
        lockedUntilMs: 0,
      );
      await _store.write(_key(accountId), jsonEncode(reset.toJson()));
      return;
    }

    final nextAttempts = config.attempts + 1;
    final lockUntil = nextAttempts >= 5 ? now + 30000 : 0;
    final updated = AppLockConfig(
      salt: config.salt,
      hash: config.hash,
      timeoutMinutes: config.timeoutMinutes,
      biometricEnabled: config.biometricEnabled,
      attempts: lockUntil > 0 ? 0 : nextAttempts,
      lockedUntilMs: lockUntil,
    );
    await _store.write(_key(accountId), jsonEncode(updated.toJson()));
    if (lockUntil > 0) {
      throw const FormatException('Too many wrong PIN attempts. Locked for 30 seconds.');
    }
    throw FormatException('Incorrect PIN. ${5 - nextAttempts} attempt(s) left.');
  }

  Future<bool> canUseBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics &&
          await _localAuth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Unlock CRM TOOL workspace',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }
}
