import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/core/backup/encrypted_backup_service.dart';

void main() {
  final service = EncryptedBackupService(iterations: 10000);

  test(
    'encrypted backup round-trips JSON without exposing plaintext',
    () async {
      const data = <String, Object?>{
        'schemaVersion': 1,
        'notes': 'private menstrual health note',
        'records': [1, 2, 3],
      };
      final bytes = await service.encrypt(data, 'strong private passphrase');
      final file = String.fromCharCodes(bytes);

      expect(file, contains('aipik-encrypted-backup'));
      expect(file, isNot(contains('private menstrual health note')));
      expect(await service.decrypt(bytes, 'strong private passphrase'), data);
    },
  );

  test('rejects wrong passphrase and modified ciphertext', () async {
    final encrypted = await service.encrypt({
      'schemaVersion': 1,
    }, 'strong private passphrase');
    await expectLater(
      service.decrypt(encrypted, 'a different passphrase'),
      throwsFormatException,
    );
    final modified = List<int>.from(encrypted);
    modified[modified.length - 8] = modified[modified.length - 8] ^ 1;
    await expectLater(
      service.decrypt(modified, 'strong private passphrase'),
      throwsFormatException,
    );
  });

  test('requires a long passphrase and rejects oversized files', () async {
    await expectLater(
      service.encrypt({'schemaVersion': 1}, 'short'),
      throwsArgumentError,
    );
    await expectLater(
      service.decrypt(
        List.filled(10 * 1024 * 1024 + 1, 0),
        'strong private passphrase',
      ),
      throwsFormatException,
    );
  });
}
