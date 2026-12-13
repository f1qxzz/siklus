import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/data/local/app_database.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

void main() {
  test('opens a schema v3 database and adds weight/activity columns', () async {
    final rawDb = sqlite3.openInMemory();
    rawDb.execute('''
      CREATE TABLE "daily_logs" (
        "id" TEXT NOT NULL,
        "date" TEXT NOT NULL UNIQUE,
        "symptoms_json" TEXT NOT NULL DEFAULT '[]',
        "mood" INTEGER,
        "energy" INTEGER,
        "sleep_hours" REAL,
        "notes" TEXT,
        "meds" TEXT,
        PRIMARY KEY ("id")
      )
    ''');
    rawDb.execute(
      "INSERT INTO daily_logs (id, date, symptoms_json, mood, sleep_hours) "
      "VALUES ('log-1', '2026-11-10', '[\"cramps\"]', 3, 7.5)",
    );
    rawDb.execute('PRAGMA user_version = 3');
    final migrated = AppDatabase(NativeDatabase.opened(rawDb));
    addTearDown(migrated.close);

    final row = await (migrated.select(migrated.dailyLogs)
          ..where((log) => log.date.equals('2026-11-10')))
        .getSingle();
    expect(row.mood, 3);
    expect(row.sleepHours, 7.5);
    expect(row.weightKg, isNull);
    expect(row.activityMinutes, isNull);
  });
}
