import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/data/app_repository.dart';
import 'package:siklus/data/local/app_database.dart';

void main() {
  late AppDatabase database;
  late AppRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = AppRepository(database);
  });

  tearDown(() => database.close());

  test('onboarding is stored and reloadable', () async {
    await repository.saveOnboarding(
      birthYear: 2000,
      averageCycleLength: 29,
      averagePeriodLength: 5,
      lastPeriod: DateTime(2026, 5, 3),
    );

    final profile = await repository.loadProfile();
    expect(profile?.birthYear, 2000);
    expect(profile?.averageCycleLength, 29);
    expect((await repository.loadFlows()).single.date, DateTime(2026, 5, 3));
  });

  test('flow stream updates immediately and date stays local', () async {
    final first = repository.watchFlows().first;
    await repository.saveFlow(DateTime(2026, 11, 10, 23, 50), 3);
    final values = await first;

    expect(values.single.date, DateTime(2026, 11, 10));
    expect(values.single.level, 3);
  });

  test(
    'quick log undo restores previous flow and cycle records atomically',
    () async {
      final date = DateTime(2026, 11, 10);
      final snapshot = await repository.captureFlowUndo(date);
      await repository.saveFlow(date, 4);
      await repository.undoFlow(date, snapshot);

      expect(await repository.loadFlows(), isEmpty);
      expect(await database.select(database.cycles).get(), isEmpty);
    },
  );

  test('full daily log validates and persists all fields atomically', () async {
    await repository.saveDailyLog(
      date: DateTime(2026, 11, 10),
      flowLevel: 2,
      symptoms: {'cramps', 'fatigue'},
      mood: 3,
      energy: 4,
      sleepHours: 7.5,
      weightKg: 58.5,
      activityMinutes: 45,
      notes: 'Mild cramps',
      meds: 'Ibuprofen 400 mg',
    );
    final row = await database.select(database.dailyLogs).getSingle();
    expect(row.date, '2026-11-10');
    expect(row.symptomsJson, '["cramps","fatigue"]');
    expect(row.sleepHours, 7.5);
    expect(row.weightKg, 58.5);
    expect(row.activityMinutes, 45);
    expect(row.notes, 'Mild cramps');
    expect(row.meds, 'Ibuprofen 400 mg');
    expect((await repository.loadFlows()).single.level, 2);
  });

  test('full log rejects invalid rating and unknown symptom code', () async {
    await expectLater(
      repository.saveDailyLog(
        date: DateTime(2026, 11, 10),
        flowLevel: 0,
        symptoms: {'unknown'},
        mood: 6,
        energy: null,
        sleepHours: 7.3,
        weightKg: null,
        activityMinutes: null,
        notes: 'x' * 1001,
        meds: null,
      ),
      throwsArgumentError,
    );
    expect(await database.select(database.dailyLogs).get(), isEmpty);
  });

  test('new cycle start completes previous period and refreshes prediction samples', () async {
    for (final day in [1, 2, 3]) {
      await repository.saveFlow(DateTime(2026, 1, day), 3);
    }
    await repository.saveFlow(DateTime(2026, 1, 4), 0);
    await repository.saveFlow(DateTime(2026, 1, 29), 3);
    final cycles = await repository.loadCompletedCycles();

    expect(cycles, hasLength(1));
    expect(cycles.single.start, DateTime(2026, 1, 1));
    expect(cycles.single.end, DateTime(2026, 1, 3));

    final predictionCycles = await repository.loadPredictionCycles();
    expect(predictionCycles, hasLength(2));
    expect(predictionCycles.last.start, DateTime(2026, 1, 29));
    expect(predictionCycles.last.end, isNull);
  });

  test('backup import merges conflicts by keeping local entries and replace swaps data', () async {
    await repository.saveDailyLog(
      date: DateTime(2026, 11, 10),
      flowLevel: 1,
      symptoms: {'cramps'},
      mood: null,
      energy: null,
      sleepHours: null,
      weightKg: null,
      activityMinutes: null,
      notes: null,
      meds: 'Vitamin D',
    );
    final exported = await repository.exportData();
    await repository.saveFlow(DateTime(2026, 11, 10), 4);

    final mergeCount = await repository.importData(exported, replace: false);
    expect(mergeCount, 0);
    expect((await repository.loadFlows()).single.level, 4);

    final replaceCount = await repository.importData(exported, replace: true);
    expect(replaceCount, greaterThan(0));
    expect((await repository.loadFlows()).single.level, 1);
    expect(
      (await repository.loadDailyLog(DateTime(2026, 11, 10)))?.meds,
      'Vitamin D',
    );
  });

  test(
    'backup import rejects malformed roots and oversized collections',
    () async {
      final empty = _backup();
      final invalid = [
        {...empty, 'schemaVersion': 2},
        {...empty, 'profiles': 'not-a-list'},
        {
          ...empty,
          'profiles': [{}, {}],
        },
        {
          ...empty,
          'settings': [{}, {}],
        },
        {...empty, 'flowEntries': List.filled(20001, const {})},
        {...empty, 'dailyLogs': List.filled(20001, const {})},
        {...empty, 'cycles': List.filled(2001, const {})},
      ];

      for (final data in invalid) {
        await expectLater(
          repository.importData(data, replace: false),
          throwsFormatException,
        );
      }
    },
  );

  test('backup import validates profile, flow and daily log fields', () async {
    const profile = {
      'id': 'profile-1',
      'birthYear': null,
      'averageCycleLength': 28,
      'averagePeriodLength': 5,
      'createdAt': '2026-01-01T00:00:00.000',
    };
    const flow = {'id': 'flow-1', 'date': '2026-01-01', 'level': 2};
    const log = {
      'id': 'log-1',
      'date': '2026-01-01',
      'symptoms': ['cramps'],
      'mood': null,
      'energy': null,
      'sleepHours': null,
      'notes': null,
    };
    final invalid = [
      _backup(
        profiles: [
          <String, Object?>{...profile, 'id': ''},
        ],
      ),
      _backup(
        profiles: [
          <String, Object?>{...profile, 'averageCycleLength': 14},
        ],
      ),
      _backup(
        profiles: [
          <String, Object?>{...profile, 'birthYear': 1800},
        ],
      ),
      _backup(
        profiles: [
          <String, Object?>{...profile, 'createdAt': 'bad'},
        ],
      ),
      _backup(
        flowEntries: [
          <String, Object?>{...flow, 'date': '2026-02-30'},
        ],
      ),
      _backup(
        flowEntries: [
          <String, Object?>{...flow, 'level': 5},
        ],
      ),
      _backup(
        dailyLogs: [
          <String, Object?>{
            ...log,
            'symptoms': ['unknown'],
          },
        ],
      ),
      _backup(
        dailyLogs: [
          <String, Object?>{...log, 'mood': 6},
        ],
      ),
      _backup(
        dailyLogs: [
          <String, Object?>{...log, 'energy': 0},
        ],
      ),
      _backup(
        dailyLogs: [
          <String, Object?>{...log, 'sleepHours': 7.3},
        ],
      ),
      _backup(
        dailyLogs: [
          <String, Object?>{...log, 'notes': 'x' * 1001},
        ],
      ),
    ];

    for (final data in invalid) {
      await expectLater(
        repository.importData(data, replace: false),
        throwsFormatException,
      );
    }
    expect(await repository.loadProfile(), isNull);
    expect(await repository.loadFlows(), isEmpty);
  });

  test('backup import validates cycles and settings', () async {
    const cycle = {
      'id': 'cycle-1',
      'startDate': '2026-01-01',
      'endDate': null,
      'periodLength': null,
      'source': 'manual',
    };
    const settings = {
      'notificationsEnabled': false,
      'dailyReminderTime': null,
      'hideSensitiveContent': true,
      'biometricLockEnabled': false,
      'themeMode': 'system',
    };
    final invalid = [
      _backup(
        cycles: [
          <String, Object?>{...cycle, 'startDate': 'bad'},
        ],
      ),
      _backup(
        cycles: [
          <String, Object?>{
            ...cycle,
            'startDate': '2026-02-01',
            'endDate': '2026-01-01',
          },
        ],
      ),
      _backup(
        cycles: [
          <String, Object?>{...cycle, 'periodLength': 15},
        ],
      ),
      _backup(
        cycles: [
          <String, Object?>{...cycle, 'source': 'automatic'},
        ],
      ),
      _backup(
        settings: [
          <String, Object?>{...settings, 'themeMode': 'sepia'},
        ],
      ),
      _backup(
        settings: [
          <String, Object?>{...settings, 'dailyReminderTime': '24:00'},
        ],
      ),
      _backup(
        settings: [
          <String, Object?>{...settings, 'notificationsEnabled': 'yes'},
        ],
      ),
    ];

    for (final data in invalid) {
      await expectLater(
        repository.importData(data, replace: false),
        throwsFormatException,
      );
    }
  });

  test('delete all removes profile, cycle, flow and daily log data', () async {
    await repository.saveOnboarding(
      birthYear: null,
      averageCycleLength: 28,
      averagePeriodLength: 5,
      lastPeriod: DateTime(2026, 11, 1),
    );
    await repository.saveThemeMode('dark');
    await repository.saveReminderSettings(enabled: true, time: '09:30');
    await repository.deleteAll();

    expect(await repository.loadProfile(), isNull);
    expect(await repository.loadFlows(), isEmpty);
    expect(await database.select(database.cycles).get(), isEmpty);
    expect(await repository.loadThemeMode(), 'system');
    expect((await repository.loadReminderSettings()).enabled, isFalse);
    expect((await repository.loadReminderSettings()).time, isNull);
  });

  test('backfilling an older period rebuilds cycles from flow order', () async {
    await repository.saveFlow(DateTime(2026, 10, 20), 3);
    await repository.saveFlow(DateTime(2026, 10, 22), 3);
    await repository.saveFlow(DateTime(2026, 9, 5), 3);
    await repository.saveFlow(DateTime(2026, 9, 7), 3);

    final cycles = await repository.loadPredictionCycles();
    expect(cycles, hasLength(2));
    expect(cycles.first.start, DateTime(2026, 9, 5));
    expect(cycles.first.end, DateTime(2026, 9, 7));
    expect(cycles.last.start, DateTime(2026, 10, 20));
    expect(cycles.last.end, isNull);

    final completed = await repository.loadCompletedCycles();
    expect(completed.single.start, DateTime(2026, 9, 5));
    expect(completed.single.end, DateTime(2026, 9, 7));
  });

  test('clearing a logged period removes its derived cycle', () async {
    await repository.saveFlow(DateTime(2026, 1, 1), 3);
    await repository.saveFlow(DateTime(2026, 1, 3), 3);
    expect(await repository.loadPredictionCycles(), hasLength(1));

    await repository.saveFlow(DateTime(2026, 1, 1), 0);
    await repository.saveFlow(DateTime(2026, 1, 3), 0);

    expect(await repository.loadPredictionCycles(), isEmpty);
    expect(await repository.loadCompletedCycles(), isEmpty);
  });

  test('spotting alone never starts a cycle', () async {
    await repository.saveFlow(DateTime(2026, 3, 10), 1);
    await repository.saveFlow(DateTime(2026, 3, 11), 1);

    expect(await repository.loadPredictionCycles(), isEmpty);
    expect(await repository.loadCompletedCycles(), isEmpty);
  });

  test('spotting only attaches to an adjacent period run', () async {
    await repository.saveFlow(DateTime(2026, 1, 1), 1); // flek awal, menempel
    await repository.saveFlow(DateTime(2026, 1, 2), 3);
    await repository.saveFlow(DateTime(2026, 1, 3), 4);
    await repository.saveFlow(DateTime(2026, 1, 4), 1); // flek akhir, menempel
    await repository.saveFlow(DateTime(2026, 1, 10), 1); // flek sendirian
    await repository.saveFlow(DateTime(2026, 1, 20), 3); // siklus berikutnya

    final cycles = await repository.loadPredictionCycles();
    expect(cycles, hasLength(2));
    expect(cycles.first.start, DateTime(2026, 1, 1));
    expect(cycles.first.end, DateTime(2026, 1, 4));
    final first = await (database.select(
      database.cycles,
    )..where((cycle) => cycle.startDate.equals('2026-01-01'))).getSingle();
    expect(first.periodLength, 4);
    expect(cycles.last.start, DateTime(2026, 1, 20));
    expect(cycles.last.end, isNull);
  });

  test('rejects flow and daily log entries dated in the future', () async {
    final future = DateTime.now().add(const Duration(days: 3));

    await expectLater(repository.saveFlow(future, 3), throwsArgumentError);
    await expectLater(
      repository.saveDailyLog(
        date: future,
        flowLevel: 3,
        symptoms: const {},
        mood: null,
        energy: null,
        sleepHours: null,
        weightKg: null,
        activityMinutes: null,
        notes: null,
        meds: null,
      ),
      throwsArgumentError,
    );
    expect(await repository.loadFlows(), isEmpty);
  });
}

Map<String, Object?> _backup({
  List<Map<String, Object?>> profiles = const [],
  List<Map<String, Object?>> cycles = const [],
  List<Map<String, Object?>> flowEntries = const [],
  List<Map<String, Object?>> dailyLogs = const [],
  List<Map<String, Object?>> settings = const [],
}) => {
  'schemaVersion': 1,
  'profiles': profiles,
  'cycles': cycles,
  'flowEntries': flowEntries,
  'dailyLogs': dailyLogs,
  'settings': settings,
};
