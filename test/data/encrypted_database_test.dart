import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/data/app_repository.dart';
import 'package:siklus/data/local/app_database.dart';

void main() {
  test('rejects malformed database encryption keys before opening a file', () {
    expect(
      () => AppDatabase.encryptedAt(File('unused.sqlite'), 'bad-key'),
      throwsArgumentError,
    );
  });

  test(
    'encrypted database reopens with its key and has no readable plaintext',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'aipik-encryption-',
      );
      final file = File(
        '${directory.path}${Platform.pathSeparator}health.sqlite',
      );
      final key = List.filled(64, 'a').join();
      try {
        final database = AppDatabase.encryptedAt(file, key);
        await database
            .into(database.profiles)
            .insert(
              ProfilesCompanion.insert(
                id: 'profile-secret-marker',
                averageCycleLength: 28,
                averagePeriodLength: 5,
                createdAt: DateTime(2026, 11, 10),
              ),
            );
        await database.close();

        final raw = utf8.decode(await file.readAsBytes(), allowMalformed: true);
        expect(raw, isNot(contains('profile-secret-marker')));

        final reopened = AppDatabase.encryptedAt(file, key);
        expect(
          await reopened
              .select(reopened.profiles)
              .getSingle()
              .then((row) => row.id),
          'profile-secret-marker',
        );
        await reopened.close();

        final wrongKey = AppDatabase.encryptedAt(file, 'b' * 64);
        await expectLater(
          wrongKey.select(wrongKey.profiles).get(),
          throwsA(anything),
        );
        await wrongKey.close();
      } finally {
        await directory.delete(recursive: true);
      }
    },
  );

  test('key rotation rekeys the open encrypted database', () async {
    final directory = await Directory.systemTemp.createTemp('aipik-rekey-');
    final file = File(
      '${directory.path}${Platform.pathSeparator}health.sqlite',
    );
    final originalKey = List.filled(64, 'c').join();
    final newKey = List.filled(64, 'd').join();
    try {
      final database = AppDatabase.encryptedAt(file, originalKey);
      await database.select(database.appSettings).get();
      await database.customStatement("PRAGMA rekey = '$newKey'");
      await database.close();

      final reopened = AppDatabase.encryptedAt(file, newKey);
      expect(
        await reopened
            .select(reopened.appSettings)
            .getSingle()
            .then((row) => row.id),
        1,
      );
      await reopened.close();
    } finally {
      await directory.delete(recursive: true);
    }
  });

  test(
    'quick log undo stays deleted after encrypted database is reopened',
    () async {
      final directory = await Directory.systemTemp.createTemp('aipik-undo-');
      final file = File(
        '${directory.path}${Platform.pathSeparator}health.sqlite',
      );
      final key = List.filled(64, 'e').join();
      final date = DateTime(2026, 11, 10);
      try {
        final database = AppDatabase.encryptedAt(file, key);
        final repository = AppRepository(database);
        final snapshot = await repository.captureFlowUndo(date);
        await repository.saveFlow(date, 2);
        expect(await repository.loadFlows(), hasLength(1));

        await repository.undoFlow(date, snapshot);
        expect(await repository.loadFlows(), isEmpty);
        await database.close();

        final reopened = AppRepository(AppDatabase.encryptedAt(file, key));
        expect(await reopened.loadFlows(), isEmpty);
        await reopened.close();
      } finally {
        await directory.delete(recursive: true);
      }
    },
  );
}
