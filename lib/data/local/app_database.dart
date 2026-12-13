import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Profiles extends Table {
  TextColumn get id => text()();
  IntColumn get birthYear => integer().nullable()();
  IntColumn get averageCycleLength => integer()();
  IntColumn get averagePeriodLength => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Cycles extends Table {
  TextColumn get id => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  IntColumn get periodLength => integer().nullable()();
  TextColumn get source => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class FlowEntries extends Table {
  TextColumn get id => text()();
  TextColumn get date => text().unique()();
  IntColumn get level => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class DailyLogs extends Table {
  TextColumn get id => text()();
  TextColumn get date => text().unique()();
  TextColumn get symptomsJson => text().withDefault(const Constant('[]'))();
  IntColumn get mood => integer().nullable()();
  IntColumn get energy => integer().nullable()();
  RealColumn get sleepHours => real().nullable()();
  RealColumn get weightKg => real().nullable()();
  IntColumn get activityMinutes => integer().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get meds => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class AppSettings extends Table {
  IntColumn get id => integer()();
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get dailyReminderTime => text().nullable()();
  BoolColumn get hideSensitiveContent =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get biometricLockEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  TextColumn get reproductiveMode =>
      text().withDefault(const Constant('standard'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Profiles, Cycles, FlowEntries, DailyLogs, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await into(appSettings)
          .insert(AppSettingsCompanion.insert(id: const Value(1)));
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.addColumn(dailyLogs, dailyLogs.meds);
      if (from < 3) {
        await migrator.addColumn(appSettings, appSettings.reproductiveMode);
      }
      if (from < 4) {
        await migrator.addColumn(dailyLogs, dailyLogs.weightKg);
        await migrator.addColumn(dailyLogs, dailyLogs.activityMinutes);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static Future<AppDatabase> openEncrypted(String key) async {
    final directory = await getApplicationSupportDirectory();
    final file = File('${directory.path}${Platform.pathSeparator}aipik.sqlite');
    return encryptedAt(file, key);
  }

  static AppDatabase encryptedAt(File file, String key) {
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(key)) {
      throw ArgumentError.value(key, 'key', 'Expected a 256-bit hex key.');
    }
    return AppDatabase(
      NativeDatabase.createInBackground(
        file,
        setup: (rawDb) {
          if (rawDb.select('PRAGMA cipher;').isEmpty) {
            throw StateError('SQLite encryption cipher is unavailable.');
          }
          rawDb.execute("PRAGMA key = '$key'");
          rawDb.select('SELECT count(*) FROM sqlite_master');
        },
      ),
    );
  }
}
