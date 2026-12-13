import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../core/crypto/database_key_store.dart';
import '../domain/period_validation.dart';
import '../domain/prediction_engine.dart';
import '../domain/symptom_catalog.dart';
import 'local/app_database.dart';

class SavedFlow {
  const SavedFlow({required this.id, required this.date, required this.level});

  final String id;
  final DateTime date;
  final int level;
}

class FlowUndoSnapshot {
  const FlowUndoSnapshot({required this.previousFlow});

  final SavedFlow? previousFlow;
}

class AppStatistics {
  const AppStatistics({
    required this.cycleLengths,
    required this.periodLengths,
    required this.recordedDays,
    required this.symptomCounts,
  });

  final List<int> cycleLengths;
  final List<int> periodLengths;
  final int recordedDays;
  final Map<String, int> symptomCounts;
}

class ReminderSettings {
  const ReminderSettings({required this.enabled, required this.time});

  final bool enabled;
  final String? time;
}

class SavedDailyLog {
  const SavedDailyLog({
    required this.symptoms,
    this.mood,
    this.energy,
    this.sleepHours,
    this.weightKg,
    this.activityMinutes,
    this.notes,
    this.meds,
  });

  final Set<String> symptoms;
  final int? mood;
  final int? energy;
  final double? sleepHours;
  final double? weightKg;
  final int? activityMinutes;
  final String? notes;
  final String? meds;
}

class AppRepository {
  AppRepository(this._database, {this.keyStore});

  final AppDatabase _database;
  final DatabaseKeyStore? keyStore;
  static const _uuid = Uuid();

  Future<Profile?> loadProfile() async =>
      _database.select(_database.profiles).getSingleOrNull();

  Stream<List<SavedFlow>> watchFlows() => _database
      .select(_database.flowEntries)
      .watch()
      .map(
        (rows) => rows
            .map(
              (row) => SavedFlow(
                id: row.id,
                date: _parseDate(row.date),
                level: row.level,
              ),
            )
            .toList(growable: false),
      );

  Future<List<SavedFlow>> loadFlows() async =>
      (await _database.select(_database.flowEntries).get())
          .map(
            (row) => SavedFlow(
              id: row.id,
              date: _parseDate(row.date),
              level: row.level,
            ),
          )
          .toList(growable: false);

  Future<FlowUndoSnapshot> captureFlowUndo(DateTime date) async {
    final localDate = _formatDate(date);
    final flow = await (_database.select(
      _database.flowEntries,
    )..where((entry) => entry.date.equals(localDate))).getSingleOrNull();
    return FlowUndoSnapshot(
      previousFlow: flow == null
          ? null
          : SavedFlow(
              id: flow.id,
              date: _parseDate(flow.date),
              level: flow.level,
            ),
    );
  }

  Future<void> undoFlow(DateTime date, FlowUndoSnapshot snapshot) async {
    final localDate = _formatDate(date);
    await _database.transaction(() async {
      await (_database.delete(
        _database.flowEntries,
      )..where((entry) => entry.date.equals(localDate))).go();
      final previous = snapshot.previousFlow;
      if (previous != null) {
        await _database
            .into(_database.flowEntries)
            .insert(
              FlowEntriesCompanion.insert(
                id: previous.id,
                date: localDate,
                level: previous.level,
              ),
            );
      }
      await _rebuildCycles();
    });
  }

  Future<List<CycleSample>> loadCompletedCycles() async =>
      (await (_database.select(_database.cycles)
                ..where((cycle) => cycle.endDate.isNotNull())
                ..orderBy([(cycle) => OrderingTerm.asc(cycle.startDate)]))
              .get())
          .map(
            (cycle) => CycleSample(
              start: _parseDate(cycle.startDate),
              end: _parseDate(cycle.endDate!),
            ),
          )
          .toList(growable: false);

  Future<List<CycleSample>> loadPredictionCycles() async =>
      (await (_database.select(
            _database.cycles,
          )..orderBy([(cycle) => OrderingTerm.asc(cycle.startDate)])).get())
          .map(
            (cycle) => CycleSample(
              start: _parseDate(cycle.startDate),
              end: cycle.endDate == null ? null : _parseDate(cycle.endDate!),
            ),
          )
          .toList(growable: false);

  Future<DateTime?> loadLatestCycleStart() async {
    final cycle =
        await (_database.select(_database.cycles)
              ..orderBy([(cycle) => OrderingTerm.desc(cycle.startDate)])
              ..limit(1))
            .getSingleOrNull();
    return cycle == null ? null : _parseDate(cycle.startDate);
  }

  Future<SavedDailyLog?> loadDailyLog(DateTime date) async {
    final row = await (_database.select(
      _database.dailyLogs,
    )..where((log) => log.date.equals(_formatDate(date)))).getSingleOrNull();
    if (row == null) return null;
    final decoded = jsonDecode(row.symptomsJson);
    return SavedDailyLog(
      symptoms: decoded is List
          ? decoded.whereType<String>().toSet()
          : const {},
      mood: row.mood,
      energy: row.energy,
      sleepHours: row.sleepHours,
      weightKg: row.weightKg,
      activityMinutes: row.activityMinutes,
      notes: row.notes,
      meds: row.meds,
    );
  }

  Future<AppStatistics> loadStatistics({int cycleLimit = 12}) async {
    final cycles = await (_database.select(
      _database.cycles,
    )..orderBy([(cycle) => OrderingTerm.asc(cycle.startDate)])).get();
    final cycleLengths = <int>[];
    for (var index = 1; index < cycles.length; index += 1) {
      final days = _parseDate(cycles[index].startDate)
          .difference(_parseDate(cycles[index - 1].startDate))
          .inDays;
      if (days >= 15 && days <= 90) cycleLengths.add(days);
    }
    final periods = cycles
        .map((cycle) => cycle.periodLength)
        .whereType<int>()
        .where((length) => length >= 1 && length <= 14)
        .toList(growable: false);
    final logs = await _database.select(_database.dailyLogs).get();
    final symptomCounts = <String, int>{};
    for (final log in logs) {
      final raw = jsonDecode(log.symptomsJson);
      if (raw is! List) continue;
      for (final symptom in raw.whereType<String>()) {
        symptomCounts.update(symptom, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    final flows = await _database.select(_database.flowEntries).get();
    return AppStatistics(
      cycleLengths: cycleLengths.length <= cycleLimit
          ? List.unmodifiable(cycleLengths)
          : List.unmodifiable(
              cycleLengths.sublist(cycleLengths.length - cycleLimit),
            ),
      periodLengths: periods.length <= cycleLimit
          ? List.unmodifiable(periods)
          : List.unmodifiable(periods.sublist(periods.length - cycleLimit)),
      recordedDays: flows.length,
      symptomCounts: Map.unmodifiable(symptomCounts),
    );
  }

  Future<ReminderSettings> loadReminderSettings() async {
    final row = await _database.select(_database.appSettings).getSingle();
    return ReminderSettings(
      enabled: row.notificationsEnabled,
      time: row.dailyReminderTime,
    );
  }

  Future<void> saveReminderSettings({
    required bool enabled,
    required String? time,
  }) async {
    await (_database.update(
      _database.appSettings,
    )..where((row) => row.id.equals(1))).write(
      AppSettingsCompanion(
        notificationsEnabled: Value(enabled),
        dailyReminderTime: Value(time),
      ),
    );
  }

  Future<String> loadThemeMode() async =>
      (await _database.select(_database.appSettings).getSingle()).themeMode;

  Future<void> saveThemeMode(String mode) async {
    if (!{'system', 'light', 'dark'}.contains(mode)) {
      throw ArgumentError.value(mode, 'mode');
    }
    await (_database.update(_database.appSettings)
          ..where((row) => row.id.equals(1)))
        .write(AppSettingsCompanion(themeMode: Value(mode)));
  }

  static const reproductiveModes = {'standard', 'pregnant', 'perimenopause'};

  Future<String> loadReproductiveMode() async =>
      (await _database.select(_database.appSettings).getSingle())
          .reproductiveMode;

  Future<void> saveReproductiveMode(String mode) async {
    if (!reproductiveModes.contains(mode)) {
      throw ArgumentError.value(mode, 'mode');
    }
    await (_database.update(_database.appSettings)
          ..where((row) => row.id.equals(1)))
        .write(AppSettingsCompanion(reproductiveMode: Value(mode)));
  }

  Future<Map<String, Object?>> exportData() async {
    final profileRows = await _database.select(_database.profiles).get();
    final cycleRows = await _database.select(_database.cycles).get();
    final flowRows = await _database.select(_database.flowEntries).get();
    final logRows = await _database.select(_database.dailyLogs).get();
    final settingsRows = await _database.select(_database.appSettings).get();
    return {
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'profiles': profileRows
          .map(
            (row) => {
              'id': row.id,
              'birthYear': row.birthYear,
              'averageCycleLength': row.averageCycleLength,
              'averagePeriodLength': row.averagePeriodLength,
              'createdAt': row.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'cycles': cycleRows
          .map(
            (row) => {
              'id': row.id,
              'startDate': row.startDate,
              'endDate': row.endDate,
              'periodLength': row.periodLength,
              'source': row.source,
            },
          )
          .toList(),
      'flowEntries': flowRows
          .map((row) => {'id': row.id, 'date': row.date, 'level': row.level})
          .toList(),
      'dailyLogs': logRows
          .map(
            (row) => {
              'id': row.id,
              'date': row.date,
              'symptoms': jsonDecode(row.symptomsJson),
              'mood': row.mood,
              'energy': row.energy,
              'sleepHours': row.sleepHours,
              'weightKg': row.weightKg,
              'activityMinutes': row.activityMinutes,
              'notes': row.notes,
              'meds': row.meds,
            },
          )
          .toList(),
      'settings': settingsRows
          .map(
            (row) => {
              'notificationsEnabled': row.notificationsEnabled,
              'dailyReminderTime': row.dailyReminderTime,
              'hideSensitiveContent': row.hideSensitiveContent,
              'biometricLockEnabled': row.biometricLockEnabled,
              'themeMode': row.themeMode,
              'reproductiveMode': row.reproductiveMode,
            },
          )
          .toList(),
    };
  }

  Future<int> importData(
    Map<String, Object?> data, {
    required bool replace,
  }) async {
    if (data['schemaVersion'] != 1) {
      throw const FormatException('Versi cadangan tidak didukung.');
    }
    final profiles = _records(data, 'profiles');
    final cycles = _records(data, 'cycles');
    final flows = _records(data, 'flowEntries');
    final logs = _records(data, 'dailyLogs');
    final settings = _records(data, 'settings');
    if (profiles.length > 1 ||
        settings.length > 1 ||
        flows.length > 20000 ||
        logs.length > 20000 ||
        cycles.length > 2000) {
      throw const FormatException(
        'Jumlah catatan dalam cadangan melewati batas.',
      );
    }
    for (final row in profiles) {
      _string(row, 'id');
      final cycle = _int(row, 'averageCycleLength');
      final period = _int(row, 'averagePeriodLength');
      final birthYear = row['birthYear'];
      if (PeriodValidation.cycleLengthError(cycle) != null ||
          PeriodValidation.periodLengthError(period) != null ||
          (birthYear != null &&
              (birthYear is! int ||
                  !PeriodValidation.isReasonableBirthYear(birthYear)))) {
        throw const FormatException('Profil di dalam cadangan tidak valid.');
      }
      DateTime.tryParse(_string(row, 'createdAt')) ??
          (throw const FormatException('Tanggal profil tidak valid.'));
    }
    for (final row in flows) {
      _string(row, 'id');
      _validDate(_string(row, 'date'));
      if (_int(row, 'level') < 0 || _int(row, 'level') > 4) {
        throw const FormatException('Aliran di dalam cadangan tidak valid.');
      }
    }
    for (final row in logs) {
      _string(row, 'id');
      _validDate(_string(row, 'date'));
      final symptoms = row['symptoms'];
      if (symptoms is! List ||
          symptoms.any((symptom) => symptom is! String) ||
          !symptomCatalog.keys.toSet().containsAll(symptoms.cast<String>())) {
        throw const FormatException('Gejala di dalam cadangan tidak valid.');
      }
      final mood = row['mood'];
      final energy = row['energy'];
      if ((mood != null && (mood is! int || mood < 1 || mood > 5)) ||
          (energy != null && (energy is! int || energy < 1 || energy > 5))) {
        throw const FormatException(
          'Mood atau energi di dalam cadangan tidak valid.',
        );
      }
      final sleep = row['sleepHours'];
      if (sleep != null &&
          (sleep is! num ||
              PeriodValidation.sleepHoursError(sleep.toDouble()) != null)) {
        throw const FormatException(
          'Durasi tidur di dalam cadangan tidak valid.',
        );
      }
      final weight = row['weightKg'];
      if (weight != null &&
          (weight is! num ||
              PeriodValidation.weightError(weight.toDouble()) != null)) {
        throw const FormatException(
          'Berat badan di dalam cadangan tidak valid.',
        );
      }
      final activity = row['activityMinutes'];
      if (activity != null &&
          (activity is! int ||
              PeriodValidation.activityError(activity) != null)) {
        throw const FormatException(
          'Aktivitas fisik di dalam cadangan tidak valid.',
        );
      }
      final notes = row['notes'];
      if (notes != null &&
          (notes is! String || PeriodValidation.notesError(notes) != null)) {
        throw const FormatException(
          'Catatan di dalam cadangan terlalu panjang.',
        );
      }
      final meds = row['meds'];
      if (meds != null &&
          (meds is! String || PeriodValidation.medsError(meds) != null)) {
        throw const FormatException('Obat di dalam cadangan terlalu panjang.');
      }
    }
    for (final row in cycles) {
      _string(row, 'id');
      _validDate(_string(row, 'startDate'));
      if (row['endDate'] != null) {
        if (row['endDate'] is! String) {
          throw const FormatException('Tanggal akhir siklus tidak valid.');
        }
        _validDate(row['endDate'] as String);
        if (_validDateTime(row['endDate'] as String)
            .isBefore(_validDateTime(_string(row, 'startDate')))) {
          throw const FormatException('Rentang tanggal siklus tidak valid.');
        }
      }
      final length = row['periodLength'];
      if (length != null &&
          (length is! int ||
              PeriodValidation.periodLengthError(length) != null)) {
        throw const FormatException(
          'Panjang haid di dalam cadangan tidak valid.',
        );
      }
      if (!{'manual', 'inferred'}.contains(row['source'])) {
        throw const FormatException('Sumber siklus tidak valid.');
      }
    }
    if (settings.isNotEmpty) {
      final row = settings.first;
      if ((row['notificationsEnabled'] is! bool) ||
          (row['hideSensitiveContent'] is! bool) ||
          (row['biometricLockEnabled'] is! bool) ||
          !{'system', 'light', 'dark'}.contains(row['themeMode']) ||
          (row['reproductiveMode'] != null &&
              !reproductiveModes.contains(row['reproductiveMode']))) {
        throw const FormatException('Pengaturan dalam cadangan tidak valid.');
      }
      final time = row['dailyReminderTime'];
      if (time != null &&
          (time is! String ||
              !RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(time))) {
        throw const FormatException(
          'Waktu pengingat dalam cadangan tidak valid.',
        );
      }
    }

    var imported = 0;
    await _database.transaction(() async {
      if (replace) {
        await _database.delete(_database.dailyLogs).go();
        await _database.delete(_database.flowEntries).go();
        await _database.delete(_database.cycles).go();
        await _database.delete(_database.profiles).go();
      }
      for (final row in profiles) {
        if (replace || await loadProfile() == null) {
          final createdAt = DateTime.tryParse(_string(row, 'createdAt'));
          if (createdAt == null) {
            throw const FormatException('Tanggal profil tidak valid.');
          }
          await _database
              .into(_database.profiles)
              .insertOnConflictUpdate(
                ProfilesCompanion.insert(
                  id: _string(row, 'id'),
                  birthYear: Value(row['birthYear'] as int?),
                  averageCycleLength: _int(row, 'averageCycleLength'),
                  averagePeriodLength: _int(row, 'averagePeriodLength'),
                  createdAt: createdAt,
                ),
              );
          imported += 1;
        }
      }
      for (final row in flows) {
        final date = _string(row, 'date');
        final exists = await (_database.select(
          _database.flowEntries,
        )..where((entry) => entry.date.equals(date))).getSingleOrNull();
        if (exists == null || replace) {
          await _database
              .into(_database.flowEntries)
              .insertOnConflictUpdate(
                FlowEntriesCompanion.insert(
                  id: _string(row, 'id'),
                  date: date,
                  level: _int(row, 'level'),
                ),
              );
          imported += 1;
        }
      }
      for (final row in cycles) {
        final id = _string(row, 'id');
        final exists = await (_database.select(
          _database.cycles,
        )..where((cycle) => cycle.id.equals(id))).getSingleOrNull();
        if (exists == null || replace) {
          await _database
              .into(_database.cycles)
              .insertOnConflictUpdate(
                CyclesCompanion.insert(
                  id: id,
                  startDate: _string(row, 'startDate'),
                  endDate: Value(row['endDate'] as String?),
                  periodLength: Value(row['periodLength'] as int?),
                  source: _string(row, 'source'),
                ),
              );
          imported += 1;
        }
      }
      for (final row in logs) {
        final date = _string(row, 'date');
        final exists = await (_database.select(
          _database.dailyLogs,
        )..where((log) => log.date.equals(date))).getSingleOrNull();
        if (exists == null || replace) {
          await _database
              .into(_database.dailyLogs)
              .insertOnConflictUpdate(
                DailyLogsCompanion.insert(
                  id: _string(row, 'id'),
                  date: date,
                  symptomsJson: Value(
                    jsonEncode(
                      (row['symptoms'] as List).whereType<String>().toList()
                        ..sort(),
                    ),
                  ),
                  mood: Value(row['mood'] as int?),
                  energy: Value(row['energy'] as int?),
                  sleepHours: Value((row['sleepHours'] as num?)?.toDouble()),
                  weightKg: Value((row['weightKg'] as num?)?.toDouble()),
                  activityMinutes: Value(row['activityMinutes'] as int?),
                  notes: Value(row['notes'] as String?),
                  meds: Value(row['meds'] as String?),
                ),
              );
          imported += 1;
        }
      }
      if (settings.isNotEmpty && replace) {
        final row = settings.first;
        await _database
            .into(_database.appSettings)
            .insertOnConflictUpdate(
              AppSettingsCompanion.insert(
                id: const Value(1),
                notificationsEnabled: Value(
                  row['notificationsEnabled'] as bool? ?? false,
                ),
                dailyReminderTime: Value(row['dailyReminderTime'] as String?),
                hideSensitiveContent: Value(
                  row['hideSensitiveContent'] as bool? ?? true,
                ),
                biometricLockEnabled: Value(
                  row['biometricLockEnabled'] as bool? ?? false,
                ),
                themeMode: Value(row['themeMode'] as String? ?? 'system'),
                reproductiveMode: Value(
                  row['reproductiveMode'] as String? ?? 'standard',
                ),
              ),
            );
      }
    });
    await _rebuildCycles();
    return imported;
  }

  List<Map<String, Object?>> _records(Map<String, Object?> data, String key) {
    final value = data[key];
    if (value is! List || value.any((record) => record is! Map)) {
      throw FormatException('Data $key di dalam cadangan tidak valid.');
    }
    return value
        .cast<Map>()
        .map((row) => Map<String, Object?>.from(row))
        .toList(growable: false);
  }

  String _string(Map<String, Object?> row, String key) {
    final value = row[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Field $key tidak valid.');
    }
    return value;
  }

  int _int(Map<String, Object?> row, String key) {
    final value = row[key];
    if (value is! int) throw FormatException('Field $key tidak valid.');
    return value;
  }

  void _validDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null || date.isUtc || _formatDate(date) != value) {
      throw const FormatException('Tanggal di dalam cadangan tidak valid.');
    }
  }

  DateTime _validDateTime(String value) => DateTime.parse(value);

  Future<void> saveOnboarding({
    required int? birthYear,
    required int averageCycleLength,
    required int averagePeriodLength,
    required DateTime? lastPeriod,
  }) async {
    await _database.transaction(() async {
      final existing = await loadProfile();
      final id = existing?.id ?? _uuid.v4();
      await _database
          .into(_database.profiles)
          .insertOnConflictUpdate(
            ProfilesCompanion.insert(
              id: id,
              birthYear: Value(birthYear),
              averageCycleLength: averageCycleLength,
              averagePeriodLength: averagePeriodLength,
              createdAt: existing?.createdAt ?? DateTime.now(),
            ),
          );
      if (lastPeriod != null) {
        final date = _formatDate(lastPeriod);
        await _saveFlowRow(date, 3);
        await _rebuildCycles();
      }
    });
  }

  Future<void> saveFlow(DateTime date, int level) async {
    _assertNotFuture(date);
    final localDate = _formatDate(date);
    await _database.transaction(() async {
      await _saveFlowRow(localDate, level);
      await _rebuildCycles();
    });
  }

  Future<void> saveDailyLog({
    required DateTime date,
    required int flowLevel,
    required Set<String> symptoms,
    required int? mood,
    required int? energy,
    required double? sleepHours,
    required double? weightKg,
    required int? activityMinutes,
    required String? notes,
    required String? meds,
  }) async {
    if (PeriodValidation.localDate(date) == null ||
        flowLevel < 0 ||
        flowLevel > 4) {
      throw ArgumentError('Invalid date or flow level.');
    }
    _assertNotFuture(date);
    if ((mood != null && (mood < 1 || mood > 5)) ||
        (energy != null && (energy < 1 || energy > 5)) ||
        PeriodValidation.sleepHoursError(sleepHours) != null ||
        PeriodValidation.weightError(weightKg) != null ||
        PeriodValidation.activityError(activityMinutes) != null ||
        PeriodValidation.notesError(notes) != null ||
        PeriodValidation.medsError(meds) != null) {
      throw ArgumentError(
        'Daily log contains values outside supported ranges.',
      );
    }
    if (!symptomCatalog.keys.toSet().containsAll(symptoms)) {
      throw ArgumentError('Daily log contains an unsupported symptom code.');
    }
    final localDate = _formatDate(date);
    await _database.transaction(() async {
      await _saveFlowRow(localDate, flowLevel);
      await _saveDailyLogRow(
        localDate: localDate,
        symptomsJson: jsonEncode(symptoms.toList()..sort()),
        mood: mood,
        energy: energy,
        sleepHours: sleepHours,
        weightKg: weightKg,
        activityMinutes: activityMinutes,
        notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
        meds: meds?.trim().isEmpty == true ? null : meds?.trim(),
      );
      await _rebuildCycles();
    });
  }

  Future<void> deleteAll() async {
    await _database.transaction(() async {
      await _database.delete(_database.dailyLogs).go();
      await _database.delete(_database.flowEntries).go();
      await _database.delete(_database.cycles).go();
      await _database.delete(_database.profiles).go();
      await (_database.update(
        _database.appSettings,
      )..where((row) => row.id.equals(1))).write(
        const AppSettingsCompanion(
          notificationsEnabled: Value(false),
          dailyReminderTime: Value(null),
          themeMode: Value('system'),
          hideSensitiveContent: Value(true),
          biometricLockEnabled: Value(false),
          reproductiveMode: Value('standard'),
        ),
      );
    });
    final keyStore = this.keyStore;
    if (keyStore == null) return;
    final previousKey = await keyStore.readExisting();
    if (previousKey == null) throw StateError('Database key is missing.');
    final nextKey = DatabaseKeyStore.generateKey();
    await _database.customStatement("PRAGMA rekey = '$nextKey'");
    try {
      await keyStore.write(nextKey);
    } catch (_) {
      await _database.customStatement("PRAGMA rekey = '$previousKey'");
      rethrow;
    }
  }

  Future<void> _saveFlowRow(String localDate, int level) async {
    final existing = await (_database.select(
      _database.flowEntries,
    )..where((entry) => entry.date.equals(localDate))).getSingleOrNull();
    if (existing == null) {
      await _database
          .into(_database.flowEntries)
          .insert(
            FlowEntriesCompanion.insert(
              id: _uuid.v4(),
              date: localDate,
              level: level,
            ),
          );
      return;
    }
    await (_database.update(_database.flowEntries)
          ..where((entry) => entry.id.equals(existing.id)))
        .write(FlowEntriesCompanion(level: Value(level)));
  }

  Future<void> _saveDailyLogRow({
    required String localDate,
    required String symptomsJson,
    required int? mood,
    required int? energy,
    required double? sleepHours,
    required double? weightKg,
    required int? activityMinutes,
    required String? notes,
    required String? meds,
  }) async {
    final existing = await (_database.select(
      _database.dailyLogs,
    )..where((log) => log.date.equals(localDate))).getSingleOrNull();
    final values = DailyLogsCompanion(
      symptomsJson: Value(symptomsJson),
      mood: Value(mood),
      energy: Value(energy),
      sleepHours: Value(sleepHours),
      weightKg: Value(weightKg),
      activityMinutes: Value(activityMinutes),
      notes: Value(notes),
      meds: Value(meds),
    );
    if (existing == null) {
      await _database
          .into(_database.dailyLogs)
          .insert(
            DailyLogsCompanion.insert(
              id: _uuid.v4(),
              date: localDate,
              symptomsJson: Value(symptomsJson),
              mood: Value(mood),
              energy: Value(energy),
              sleepHours: Value(sleepHours),
              weightKg: Value(weightKg),
              activityMinutes: Value(activityMinutes),
              notes: Value(notes),
              meds: Value(meds),
            ),
          );
      return;
    }
    await (_database.update(
      _database.dailyLogs,
    )..where((log) => log.id.equals(existing.id))).write(values);
  }

  void _assertNotFuture(DateTime date) {
    final today = DateTime.now();
    final localDate = DateTime(date.year, date.month, date.day);
    final localToday = DateTime(today.year, today.month, today.day);
    if (localDate.isAfter(localToday)) {
      throw ArgumentError.value(
        date,
        'date',
        'Catatan tidak boleh untuk tanggal mendatang.',
      );
    }
  }

  // ponytail: satu sumber kebenaran — semua cycle diturunkan ulang dari
  // urutan flow log setiap ada perubahan (simpan, backfill, edit, undo).
  // Flek (level 1) tak memulai siklus — cuma nempel ke run haid
  // berkelanjutan di sebelahnya.
  Future<void> _rebuildCycles() async {
    final rows =
        await (_database.select(_database.flowEntries)
              ..where((entry) => entry.level.isBiggerThanValue(0))
              ..orderBy([(entry) => OrderingTerm.asc(entry.date)]))
            .get();
    final spotting = <String>{
      for (final row in rows)
        if (row.level == 1) row.date,
    };
    final starts = <String>[];
    final ends = <String>[];
    for (final row in rows) {
      if (row.level < 2) continue;
      final isNewCycle =
          starts.isEmpty ||
          _parseDate(row.date).difference(_parseDate(starts.last)).inDays >= 15;
      if (isNewCycle) {
        starts.add(row.date);
        ends.add(row.date);
      } else {
        ends[ends.length - 1] = row.date;
      }
    }
    // flek yang menempel ikut jadi bagian siklusnya, tapi dua run tak
    // boleh tumpang tindih — clamp ke run tetangga.
    for (var index = 0; index < starts.length; index += 1) {
      var start = _parseDate(starts[index]);
      while (true) {
        final candidate = start.subtract(const Duration(days: 1));
        if (!spotting.contains(_formatDate(candidate))) break;
        if (index > 0 && !candidate.isAfter(_parseDate(ends[index - 1]))) {
          break;
        }
        start = candidate;
      }
      var end = _parseDate(ends[index]);
      while (true) {
        final candidate = end.add(const Duration(days: 1));
        if (!spotting.contains(_formatDate(candidate))) break;
        if (index + 1 < starts.length &&
            !candidate.isBefore(_parseDate(starts[index + 1]))) {
          break;
        }
        end = candidate;
      }
      starts[index] = _formatDate(start);
      ends[index] = _formatDate(end);
    }
    // ponytail: id cycle dipertahankan per startDate supaya backup/export lama
    // tetap match saat merge — id baru tiap rebuild membuat import hitung duplikat.
    final existing = await _database.select(_database.cycles).get();
    final idByStart = {for (final cycle in existing) cycle.startDate: cycle.id};
    final planIds = [
      for (final start in starts) idByStart[start] ?? _uuid.v4(),
    ];
    final keepIds = planIds.where(idByStart.containsValue).toSet();
    if (keepIds.isEmpty) {
      await _database.delete(_database.cycles).go();
    } else {
      await (_database.delete(
        _database.cycles,
      )..where((cycle) => cycle.id.isNotIn(keepIds))).go();
    }
    for (var index = 0; index < starts.length; index += 1) {
      final isLatest = index == starts.length - 1;
      final length =
          _parseDate(ends[index]).difference(_parseDate(starts[index])).inDays +
          1;
      final periodLength = length >= 1 && length <= 14 ? length : null;
      await _database
          .into(_database.cycles)
          .insert(
            CyclesCompanion.insert(
              id: planIds[index],
              startDate: starts[index],
              endDate: isLatest
                  ? const Value<String?>(null)
                  : Value(ends[index]),
              periodLength: isLatest || periodLength == null
                  ? const Value<int?>(null)
                  : Value(periodLength),
              source: 'inferred',
            ),
            mode: InsertMode.insertOrReplace,
          );
    }
  }

  Future<void> close() => _database.close();

  static String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static DateTime _parseDate(String date) {
    final parts = date.split('-').map(int.parse).toList(growable: false);
    return DateTime(parts[0], parts[1], parts[2]);
  }
}
