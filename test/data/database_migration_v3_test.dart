import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/data/local/app_database.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

void main() {
  test('opens a schema v2 database and adds reproductive_mode', () async {
    final rawDb = sqlite3.openInMemory();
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
    rawDb.execute('''
      CREATE TABLE "daily_logs" (
        "id" TEXT NOT NULL,
        "date" TEXT NOT NULL UNIQUE,
        "symptoms_json" TEXT NOT NULL DEFAULT '[]',
        "mood" INTEGER,
        "energy" INTEGER,
        "sleep_hours" REAL,
        "notes" TEXT,
        PRIMARY KEY ("id")
      )
    ''');
    rawDb.execute(
      "INSERT INTO app_settings (id, notifications_enabled, theme_mode) "
      "VALUES (1, 1, 'dark')",
    );
    rawDb.execute('PRAGMA user_version = 2');
    final migrated = AppDatabase(NativeDatabase.opened(rawDb));
    addTearDown(migrated.close);

    final row = await (migrated.select(migrated.appSettings)
          ..where((settings) => settings.id.equals(1)))
        .getSingle();
    expect(row.reproductiveMode, 'standard');
    expect(row.themeMode, 'dark');
    expect(row.notificationsEnabled, isTrue);
  });
}
