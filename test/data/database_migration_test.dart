import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/data/local/app_database.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

void main() {
  test('opens a schema v1 database and migrates daily logs', () async {
    final rawDb = sqlite3.openInMemory();
    rawDb.execute('''
      CREATE TABLE "daily_logs" (
        "id" TEXT NOT NULL,
        "date" TEXT NOT NULL,
        "symptoms_json" TEXT NOT NULL DEFAULT '[]',
        "mood" INTEGER,
        "energy" INTEGER,
        "sleep_hours" REAL,
        "notes" TEXT,
        PRIMARY KEY ("id"),
        UNIQUE ("date")
      )
    ''');
    rawDb.execute(
      "INSERT INTO daily_logs (id, date, symptoms_json, notes) "
      "VALUES ('log-1', '2026-11-10', '[\"cramps\"]', 'catatan lama')",
    );
    rawDb.execute('''
      CREATE TABLE "app_settings" (
        "id" INTEGER NOT NULL,
        "notifications_enabled" INTEGER NOT NULL DEFAULT 0
          CHECK ("notifications_enabled" IN (0, 1)),
        "daily_reminder_time" TEXT,
        "hide_sensitive_content" INTEGER NOT NULL DEFAULT 1
          CHECK ("hide_sensitive_content" IN (0, 1)),
        "biometric_lock_enabled" INTEGER NOT NULL DEFAULT 0
          CHECK ("biometric_lock_enabled" IN (0, 1)),
        "theme_mode" TEXT NOT NULL DEFAULT 'system',
        PRIMARY KEY ("id")
      )
    ''');
    rawDb.execute(
      "INSERT INTO app_settings (id, theme_mode) VALUES (1, 'system')",
    );
    rawDb.execute('PRAGMA user_version = 1');
    final migrated = AppDatabase(NativeDatabase.opened(rawDb));
    addTearDown(migrated.close);

    final row = await (migrated.select(migrated.dailyLogs)
          ..where((log) => log.id.equals('log-1')))
        .getSingle();
    expect(row.meds, isNull);
    expect(row.notes, 'catatan lama');
    expect(row.symptomsJson, '["cramps"]');

    final settings =
        await (migrated.select(migrated.appSettings)
              ..where((s) => s.id.equals(1)))
            .getSingle();
    expect(settings.reproductiveMode, 'standard');
  });
}
