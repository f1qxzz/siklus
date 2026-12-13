import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Owns the random database key. Key material is never returned to logs or UI.
class DatabaseKeyStore {
  DatabaseKeyStore(this._storage);

  static const _storageKey = 'aipik.database-key.v1';
  final FlutterSecureStorage _storage;

  Future<String> getOrCreate() async {
    final existing = await readExisting();
    if (existing != null && _isValidKey(existing)) return existing;
    final key = generateKey();
    await write(key);
    return key;
  }

  Future<String?> readExisting() => _storage.read(key: _storageKey);

  Future<void> write(String key) async {
    if (!_isValidKey(key)) throw ArgumentError.value(key, 'key');
    await _storage.write(key: _storageKey, value: key);
    final persisted = await _storage.read(key: _storageKey);
    if (persisted != key) {
      throw StateError('Database key could not be persisted securely.');
    }
  }

  static String generateKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  Future<void> delete() => _storage.delete(key: _storageKey);

  bool _isValidKey(String value) => RegExp(r'^[a-f0-9]{64}$').hasMatch(value);
}
