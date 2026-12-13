import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

class EncryptedBackupService {
  EncryptedBackupService({this.iterations = 310000});

  static const _format = 'aipik-encrypted-backup';
  static const _version = 1;
  static const _maxBytes = 10 * 1024 * 1024;
  final int iterations;
  final _cipher = AesGcm.with256bits();

  Future<List<int>> encrypt(
    Map<String, Object?> data,
    String passphrase,
  ) async {
    _checkPassphrase(passphrase);
    final salt = _randomBytes(16);
    final key = await _derive(passphrase, salt, iterations);
    final box = await _cipher.encrypt(
      utf8.encode(jsonEncode(data)),
      secretKey: key,
      aad: utf8.encode('$_format:$_version'),
    );
    final bytes = utf8.encode(
      jsonEncode({
        'format': _format,
        'version': _version,
        'kdf': 'pbkdf2-hmac-sha256',
        'iterations': iterations,
        'salt': base64Encode(salt),
        'nonce': base64Encode(box.nonce),
        'ciphertext': base64Encode(box.cipherText),
        'mac': base64Encode(box.mac.bytes),
      }),
    );
    if (bytes.length > _maxBytes) {
      throw const FormatException('Cadangan melebihi batas 10 MB.');
    }
    return bytes;
  }

  Future<Map<String, Object?>> decrypt(
    List<int> bytes,
    String passphrase,
  ) async {
    if (bytes.isEmpty || bytes.length > _maxBytes) {
      throw const FormatException(
        'Ukuran cadangan tidak valid (maksimal 10 MB).',
      );
    }
    _checkPassphrase(passphrase);
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic> ||
          decoded['format'] != _format ||
          decoded['version'] != _version ||
          decoded['kdf'] != 'pbkdf2-hmac-sha256') {
        throw const FormatException('Format cadangan tidak didukung.');
      }
      final count = decoded['iterations'];
      if (count is! int || count < 10000 || count > 1000000) {
        throw const FormatException('Parameter keamanan cadangan tidak valid.');
      }
      final salt = _decodeField(decoded, 'salt');
      final nonce = _decodeField(decoded, 'nonce');
      final ciphertext = _decodeField(decoded, 'ciphertext');
      final macBytes = _decodeField(decoded, 'mac');
      if (salt.length != 16 || nonce.length != 12 || macBytes.length != 16) {
        throw const FormatException('Header cadangan rusak.');
      }
      final box = SecretBox(ciphertext, nonce: nonce, mac: Mac(macBytes));
      final key = await _derive(passphrase, salt, count);
      final clear = await _cipher.decrypt(
        box,
        secretKey: key,
        aad: utf8.encode('$_format:$_version'),
      );
      final data = jsonDecode(utf8.decode(clear));
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Isi cadangan tidak valid.');
      }
      return Map<String, Object?>.from(data);
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Kata sandi salah atau file cadangan rusak.');
    }
  }

  Future<SecretKey> _derive(String passphrase, List<int> salt, int rounds) =>
      Pbkdf2.hmacSha256(
        iterations: rounds,
        bits: 256,
      ).deriveKeyFromPassword(password: passphrase, nonce: salt);

  List<int> _decodeField(Map<String, dynamic> map, String field) {
    final value = map[field];
    if (value is! String) {
      throw const FormatException('Header cadangan tidak valid.');
    }
    return base64Decode(value);
  }

  List<int> _randomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(
      length,
      (_) => random.nextInt(256),
      growable: false,
    );
  }

  void _checkPassphrase(String passphrase) {
    if (passphrase.trim().length < 12) {
      throw ArgumentError('Kata sandi cadangan harus minimal 12 karakter.');
    }
  }
}
