import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

abstract class SecureKVStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Encrypted local app-support file store using HMAC-SHA256 CTR stream cipher
/// with Encrypt-then-MAC authentication. Used as a safe fallback if Windows
/// Credential Manager or OS keystore returns an error.
class EncryptedFileKVStore implements SecureKVStore {
  EncryptedFileKVStore({Directory? baseDirectory}) : _baseDir = baseDirectory;

  final Directory? _baseDir;

  Future<Directory> _dir() async {
    if (_baseDir != null) {
      if (!await _baseDir.exists()) {
        await _baseDir.create(recursive: true);
      }
      return _baseDir;
    }
    final support = await getApplicationSupportDirectory();
    if (!await support.exists()) {
      await support.create(recursive: true);
    }
    return support;
  }

  Future<File> _keyFile() async =>
      File(p.join((await _dir()).path, '.crm_kv.key'));
  Future<File> _dataFile() async =>
      File(p.join((await _dir()).path, '.crm_kv.enc'));

  Future<List<int>> _loadOrCreateMasterKey() async {
    final f = await _keyFile();
    if (await f.exists()) {
      final raw = (await f.readAsString()).trim();
      final decoded = base64Decode(raw);
      if (decoded.length == 32) return decoded;
    }
    final rng = Random.secure();
    final key = List<int>.generate(32, (_) => rng.nextInt(256));
    await f.writeAsString(base64Encode(key), flush: true);
    return key;
  }

  List<int> _deriveSubkey(List<int> master, String label) {
    return Hmac(sha256, master).convert(utf8.encode(label)).bytes;
  }

  List<int> _xorStream(List<int> encKey, List<int> nonce, List<int> input) {
    final out = List<int>.filled(input.length, 0);
    final blockCount = (input.length + 31) ~/ 32;
    for (var i = 0; i < blockCount; i++) {
      final ctr = <int>[
        ...nonce,
        (i >> 24) & 0xff,
        (i >> 16) & 0xff,
        (i >> 8) & 0xff,
        i & 0xff,
      ];
      final keystream = Hmac(sha256, encKey).convert(ctr).bytes;
      final start = i * 32;
      final end = min(input.length, start + 32);
      for (var j = start; j < end; j++) {
        out[j] = input[j] ^ keystream[j - start];
      }
    }
    return out;
  }

  bool _constEq(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  Future<Map<String, String>> _loadAll() async {
    final f = await _dataFile();
    if (!await f.exists()) return {};
    try {
      final master = await _loadOrCreateMasterKey();
      final encKey = _deriveSubkey(master, 'crm-kv-enc-v1');
      final macKey = _deriveSubkey(master, 'crm-kv-mac-v1');
      final raw = jsonDecode(await f.readAsString());
      if (raw is! Map<String, dynamic>) return {};
      final nonce = base64Decode(raw['n'] as String);
      final cipher = base64Decode(raw['c'] as String);
      final mac = base64Decode(raw['m'] as String);
      final expected = Hmac(
        sha256,
        macKey,
      ).convert([...nonce, ...cipher]).bytes;
      if (!_constEq(mac, expected)) return {};
      final plain = _xorStream(encKey, nonce, cipher);
      final map = jsonDecode(utf8.decode(plain));
      if (map is! Map) return {};
      return map.map((k, v) => MapEntry(k.toString(), v.toString()));
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveAll(Map<String, String> entries) async {
    final f = await _dataFile();
    final master = await _loadOrCreateMasterKey();
    final encKey = _deriveSubkey(master, 'crm-kv-enc-v1');
    final macKey = _deriveSubkey(master, 'crm-kv-mac-v1');
    final rng = Random.secure();
    final nonce = List<int>.generate(16, (_) => rng.nextInt(256));
    final plain = utf8.encode(jsonEncode(entries));
    final cipher = _xorStream(encKey, nonce, plain);
    final mac = Hmac(sha256, macKey).convert([...nonce, ...cipher]).bytes;
    final envelope = jsonEncode({
      'v': 1,
      'n': base64Encode(nonce),
      'c': base64Encode(cipher),
      'm': base64Encode(mac),
    });
    await f.writeAsString(envelope, flush: true);
  }

  @override
  Future<String?> read(String key) async {
    final map = await _loadAll();
    return map[key];
  }

  @override
  Future<void> write(String key, String value) async {
    final map = await _loadAll();
    map[key] = value;
    await _saveAll(map);
  }

  @override
  Future<void> delete(String key) async {
    final map = await _loadAll();
    if (map.remove(key) != null) {
      await _saveAll(map);
    }
  }
}

/// Primary store delegates to [FlutterSecureStorage], falling back seamlessly to
/// [EncryptedFileKVStore] if the OS credential backend throws an error.
class SafeSecureKVStore implements SecureKVStore {
  SafeSecureKVStore({SecureKVStore? primary, SecureKVStore? fallback})
    : _primary = primary ?? const _RawFlutterSecureKVStore(),
      _fallback = fallback ?? EncryptedFileKVStore();

  final SecureKVStore _primary;
  final SecureKVStore _fallback;

  @override
  Future<String?> read(String key) async {
    try {
      final val = await _primary.read(key);
      if (val != null) return val;
    } catch (_) {
      // Fall through to encrypted local file backup.
    }
    try {
      return await _fallback.read(key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await _primary.write(key, value);
      // Keep fallback clear when primary succeeds to avoid stale copies.
      try {
        await _fallback.delete(key);
      } catch (_) {}
      return;
    } catch (_) {
      await _fallback.write(key, value);
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      await _primary.delete(key);
    } catch (_) {}
    try {
      await _fallback.delete(key);
    } catch (_) {}
  }
}

class _RawFlutterSecureKVStore implements SecureKVStore {
  const _RawFlutterSecureKVStore();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}
