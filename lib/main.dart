import 'dart:async';
import 'dart:convert';
import 'dart:math' show cos, sin, pi;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siklus/core/crypto/database_key_store.dart';
import 'package:siklus/data/app_repository.dart';
import 'package:siklus/data/local/app_database.dart';
import 'package:siklus/features/logging/full_log_sheet.dart';
import 'package:siklus/domain/prediction_engine.dart';
import 'package:siklus/domain/calendar_day_state.dart';
import 'package:siklus/domain/pregnancy_estimate.dart';
import 'package:siklus/domain/partner_summary.dart';
import 'package:siklus/domain/widget_payload.dart';
import 'package:home_widget/home_widget.dart';
import 'package:siklus/domain/symptom_catalog.dart';
import 'package:file_picker/file_picker.dart';
import 'package:siklus/core/backup/encrypted_backup_service.dart';
import 'package:siklus/core/notifications/local_reminder_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final keyStore = DatabaseKeyStore(const FlutterSecureStorage());
    final key = await keyStore.getOrCreate();
    final database = await AppDatabase.openEncrypted(key);
    final reminders = LocalReminderService();
    try {
      await reminders.initialize(
        onReminderOpened: () => homeKey.currentState?.openTodayLog(),
      );
    } catch (_) {
      // App data remains available if OS notification setup is unavailable.
    }
    runApp(
      ProviderScope(
        child: MyApp(
          repository: AppRepository(database, keyStore: keyStore),
          reminderService: reminders,
        ),
      ),
    );
  } catch (_) {
    runApp(const _StartupFailureApp());
  }
}

final homeKey = GlobalKey<_SiklusHomeState>();

class _StartupFailureApp extends StatelessWidget {
  const _StartupFailureApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 44),
              const SizedBox(height: 16),
              const Text(
                'Penyimpanan lokal belum bisa dibuka. Data kamu tidak diubah.',
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: main, child: const Text('Coba lagi')),
            ],
          ),
        ),
      ),
    ),
  );
}

// Soft pastel palette — blush sand / dusty slate dengan aksen dusty.
const _ink = Color(0xFF45404E);
const _paper = Color(0xFFF4F0EB);
const _surface = Color(0xFFFCFAF7);
const _darkPaper = Color(0xFF232333);
const _darkSurface = Color(0xFF2F2D42);
const _clay = Color(0xFFBC7F6C);
const _sage = Color(0xFF73907B);
const _softCoral = Color(0xFFE8B4A8);
const _blue = Color(0xFF6E89AC);
const _blueDark = Color(0xFFAEC9EC);
// Token semantik.
const _darkText = Color(0xFFECEAF1);
const _darkMuted = Color(0xFFB7B3C7);
const _warning = Color(0xFFB8895A);
const _warningDark = Color(0xFFE3C69B);
const _danger = Color(0xFFC96F68);
const _dangerDark = Color(0xFFE8AFA8);
const _luteal = Color(0xFF8D74B4);
const _lutealDark = Color(0xFFC5B8E3);
const _fertile = Color(0xFF5F8A92);
const _fertileDark = Color(0xFFB7E0DC);

Color _accentFor(BuildContext context, Color lightAccent) {
  if (Theme.of(context).brightness != Brightness.dark) return lightAccent;
  if (lightAccent == _clay) return _softCoral;
  if (lightAccent == _sage) return const Color(0xFFA9C6B0);
  return const Color(0xFFC5B8D3);
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const blur = 14.0;
    const radius = 24.0;
    const tint = Color(0xFF8FA9C6);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF2F2D42) : const Color(0xFFFCFAF7);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tint.withValues(alpha: isDark ? 0.16 : 0.12),
                base.withValues(alpha: isDark ? 0.55 : 0.86),
              ],
            ),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.17)
                  : const Color(0x14102A44),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? const Color(0x66000000)
                    : const Color(0x22102A44),
                blurRadius: 30,
                spreadRadius: -4,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

Widget _blob(Color color, double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );

Widget _wallpaper(BuildContext context, Widget child) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return Stack(
    fit: StackFit.expand,
    children: [
      ColoredBox(color: isDark ? _darkPaper : _paper),
      if (isDark) ...[
        Positioned(top: -130, right: -120, child: _blob(const Color(0xFF343A5C), 360)),
        Positioned(left: -150, top: 170, child: _blob(const Color(0xFF2B3D4A), 320)),
        Positioned(bottom: -170, right: -110, child: _blob(const Color(0xFF40303F), 400)),
      ] else ...[
        Positioned(top: -120, right: -110, child: _blob(const Color(0xFFC4D6EA), 330)),
        Positioned(left: -140, top: 130, child: _blob(const Color(0xFFE3DEEF), 270)),
        Positioned(bottom: -160, right: -90, child: _blob(const Color(0xFFEBD2CE), 380)),
        Positioned(bottom: 130, left: -130, child: _blob(const Color(0xFFD2E4D5), 240)),
      ],
      child,
    ],
  );
}

Widget _reveal(int i, Widget child) => TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 420 + i * 95),
      tween: Tween(begin: 0, end: 1),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 26 * (1 - v)),
          child: child,
        ),
      ),
      child: child,
    );

enum _TabGlyph { cycle, calendar, chart, gear }

class _StrokeIcon extends StatelessWidget {
  const _StrokeIcon({required this.glyph, required this.color});

  final _TabGlyph glyph;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: const Size.square(22),
        painter: _StrokeIconPainter(glyph, color),
      );
}

class _DonutSlice {
  const _DonutSlice(this.value, this.color);
  final double value;
  final Color color;
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter(this.slices);
  final List<_DonutSlice> slices;

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<double>(0, (a, s) => a + s.value);
    if (total == 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(
      center: center,
      radius: size.shortestSide / 2 - 10,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18;
    var start = -pi / 2;
    for (final s in slices) {
      final sweep = (s.value / total) * 2 * pi;
      paint.color = s.color;
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => old.slices != slices;
}

class _StrokeIconPainter extends CustomPainter {
  const _StrokeIconPainter(this.glyph, this.color);

  final _TabGlyph glyph;
  final Color color;

  Paint _stroke() => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.8
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final p = _stroke();
    switch (glyph) {
      case _TabGlyph.cycle:
        canvas.drawArc(
          const Rect.fromLTWH(3, 3, 18, 18),
          0,
          312 * pi / 180,
          false,
          p,
        );
        final arrow = Path()
          ..moveTo(21, 4.5)
          ..lineTo(21, 9.5)
          ..lineTo(16, 9.5);
        canvas.drawPath(arrow, p);
      case _TabGlyph.calendar:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 5, 18, 16),
            const Radius.circular(3.2),
          ),
          p,
        );
        canvas.drawLine(const Offset(8, 3), const Offset(8, 8.5), p);
        canvas.drawLine(const Offset(16, 3), const Offset(16, 8.5), p);
        canvas.drawLine(const Offset(3, 10.5), const Offset(21, 10.5), p);
      case _TabGlyph.chart:
        canvas.drawLine(const Offset(4, 20), const Offset(4, 10.5), p);
        canvas.drawLine(const Offset(10, 20), const Offset(10, 4), p);
        canvas.drawLine(const Offset(16, 20), const Offset(16, 13), p);
        canvas.drawLine(const Offset(2, 20), const Offset(22, 20), p);
      case _TabGlyph.gear:
        canvas.drawCircle(const Offset(12, 12), 3.4, p);
        for (var i = 0; i < 8; i++) {
          final a = i * pi / 4;
          canvas.drawLine(
            Offset(12 + 6.05 * cos(a), 12 + 6.05 * sin(a)),
            Offset(12 + 8.4 * cos(a), 12 + 8.4 * sin(a)),
            p,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_StrokeIconPainter old) =>
      old.glyph != glyph || old.color != color;
}

class _PulseIcon extends StatefulWidget {
  const _PulseIcon({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  State<_PulseIcon> createState() => _PulseIconState();
}

class _PulseIconState extends State<_PulseIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(count: 3, reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: Tween(begin: 1.0, end: 1.16).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
        ),
        child: Icon(widget.icon, color: widget.color),
      );
}

class _GlassTabBar extends StatelessWidget {
  const _GlassTabBar({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _tabs = [
    (_TabGlyph.cycle, 'Ringkasan'),
    (_TabGlyph.calendar, 'Kalender'),
    (_TabGlyph.chart, 'Statistik'),
    (_TabGlyph.gear, 'Atur'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final active = isDark ? _blueDark : _blue;
    final inactive = isDark ? _darkMuted : Theme.of(context).colorScheme.onSurfaceVariant;
    final base = isDark ? const Color(0xFF2F2D42) : const Color(0xFFFCFAF7);
    return Container(
      height: 92,
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _blue.withValues(alpha: isDark ? 0.22 : 0.16),
                  base.withValues(alpha: isDark ? 0.55 : 0.62),
                ],
              ),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.14)
                    : Colors.white.withValues(alpha: 0.75),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? const Color(0x80000000)
                      : const Color(0x22202E40),
                  blurRadius: 34,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Row(
              children: List.generate(_tabs.length, (i) {
                final selected = i == index;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? active.withValues(alpha: 0.18)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: _StrokeIcon(
                            glyph: _tabs[i].$1,
                            color: selected ? active : inactive,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _tabs[i].$2,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            color: selected ? active : inactive,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.initiallyOnboarded = false,
    this.repository,
    this.reminderService,
  });

  final bool initiallyOnboarded;
  final AppRepository? repository;
  final LocalReminderService? reminderService;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;
  late final AppRepository _repository =
      widget.repository ?? AppRepository(AppDatabase(NativeDatabase.memory()));

  @override
  void dispose() {
    unawaited(_repository.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AIPIK',
    debugShowCheckedModeBanner: false,
    themeMode: _themeMode,
    darkTheme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _darkPaper,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: _clay,
            brightness: Brightness.dark,
          ).copyWith(
            primary: _softCoral,
            onPrimary: _ink,
            surface: _darkSurface,
            onSurface: _darkText,
            onSurfaceVariant: _darkMuted,
            error: _dangerDark,
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _darkPaper,
        foregroundColor: _darkText,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: _darkSurface,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: _darkSurface,
        surfaceTintColor: Colors.transparent,
      ),
    ),
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: _paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _clay,
        primary: _clay,
        surface: _surface,
        onSurface: _ink,
        error: _danger,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _paper,
        foregroundColor: _ink,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: _surface,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: _surface,
        surfaceTintColor: Colors.transparent,
      ),
    ),
    home: SiklusHome(
      initiallyOnboarded: widget.initiallyOnboarded,
      repository: _repository,
      reminderService: widget.reminderService,
      key: homeKey,
      onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
    ),
  );
}

enum FlowLevel { none, spotting, light, medium, heavy }

extension FlowLabel on FlowLevel {
  String get label => switch (this) {
    FlowLevel.none => 'Tidak ada',
    FlowLevel.spotting => 'Flek',
    FlowLevel.light => 'Ringan',
    FlowLevel.medium => 'Sedang',
    FlowLevel.heavy => 'Banyak',
  };
}

class FlowEntry {
  const FlowEntry({
    required this.date,
    required this.flow,
    this.symptoms = const {},
    this.mood,
    this.energy,
    this.sleepHours,
    this.notes,
  });
  final DateTime date;
  final FlowLevel flow;
  final Set<String> symptoms;
  final int? mood;
  final int? energy;
  final double? sleepHours;
  final String? notes;
}

class SiklusHome extends StatefulWidget {
  const SiklusHome({
    super.key,
    this.initiallyOnboarded = false,
    this.onThemeModeChanged,
    required this.repository,
    this.reminderService,
  });

  final bool initiallyOnboarded;
  final ValueChanged<ThemeMode>? onThemeModeChanged;
  final AppRepository repository;
  final LocalReminderService? reminderService;

  @override
  State<SiklusHome> createState() => _SiklusHomeState();
}

class _SiklusHomeState extends State<SiklusHome> {
  late bool _onboarded;
  int _onboardingStep = -1;
  int _tab = 0;
  int? _birthYear;
  int _cycleLength = 28;
  int _periodLength = 5;
  DateTime? _lastPeriod;
  bool _lastPeriodSkipped = false;
  DateTime _calendarMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime.now();
  final List<FlowEntry> _entries = [];
  List<CycleSample> _predictionCycles = const [];
  AppStatistics _statistics = const AppStatistics(
    cycleLengths: [],
    periodLengths: [],
    recordedDays: 0,
    symptomCounts: {},
  );
  int _statisticsRange = 3;
  bool _reminderEnabled = false;
  String? _reminderTime;
  String _reproductiveMode = 'standard';
  bool _restored = false;

  @override
  void initState() {
    super.initState();
    _onboarded = widget.initiallyOnboarded;
    _restoreLocalData();
  }

  Future<void> _restoreLocalData() async {
    try {
      final profile = await widget.repository.loadProfile();
      final flows = await widget.repository.loadFlows();
      final cycles = await widget.repository.loadPredictionCycles();
      final latestStart = await widget.repository.loadLatestCycleStart();
      final statistics = await widget.repository.loadStatistics();
      final reminderSettings = await widget.repository.loadReminderSettings();
      final themeMode = await widget.repository.loadThemeMode();
      final reproductiveMode = await widget.repository.loadReproductiveMode();
      final parsedTheme = switch (themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
      if (!mounted) return;
      setState(() {
        _entries
          ..clear()
          ..addAll(
            flows.map(
              (entry) => FlowEntry(
                date: entry.date,
                flow: FlowLevel
                    .values[entry.level.clamp(0, FlowLevel.values.length - 1)],
              ),
            ),
          );
        _predictionCycles = cycles;
        _lastPeriod = latestStart;
        _statistics = statistics;
        _reminderEnabled = reminderSettings.enabled;
        _reminderTime = reminderSettings.time;
        _reproductiveMode = reproductiveMode;
        if (profile != null) {
          _onboarded = true;
          _cycleLength = profile.averageCycleLength;
          _periodLength = profile.averagePeriodLength;
          _birthYear = profile.birthYear;
        }
        _restored = true;
      });
      widget.onThemeModeChanged?.call(parsedTheme);
      unawaited(_updateHomeWidget());
    } catch (_) {
      if (mounted) {
        _message(
          'Data lokal belum bisa dibuka. Coba tutup lalu buka aplikasi lagi.',
        );
        setState(() => _restored = true);
      }
    }
  }

  Future<void> _nextOnboarding() async {
    if (_onboardingStep == 2 && (_cycleLength < 15 || _cycleLength > 90)) {
      _message('Panjang siklus harus 15–90 hari.');
      return;
    }
    if (_onboardingStep == 3 && (_periodLength < 1 || _periodLength > 14)) {
      _message('Lama haid harus 1–14 hari.');
      return;
    }
    setState(() {
      if (_onboardingStep == 4) {
        _onboardingStep = 5;
      } else if (_onboardingStep < 5) {
        _onboardingStep += 1;
      } else {
        _onboardingStep = -2;
      }
    });
    if (_onboardingStep == -2) {
      try {
        await widget.repository.saveOnboarding(
          birthYear: _birthYear,
          averageCycleLength: _cycleLength,
          averagePeriodLength: _periodLength,
          lastPeriod: _lastPeriodSkipped ? null : _lastPeriod,
        );
        if (!mounted) return;
        setState(() {
          _onboarded = true;
          _onboardingStep = -1;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() => _onboardingStep = 5);
        _message('Belum bisa menyimpan. Data kamu tetap aman; coba lagi.');
      }
    }
  }

  void _backOnboarding() => setState(() {
    if (_onboardingStep > 1) {
      _onboardingStep -= 1;
    } else {
      _onboardingStep = -1;
    }
  });

  Future<void> _pickLastPeriod() async {
    final today = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _lastPeriod ?? today,
      firstDate: DateTime(today.year - 2),
      lastDate: today,
      helpText: 'Pilih hari pertama haid terakhir',
    );
    if (selected != null) {
      setState(() {
        _lastPeriod = DateTime(selected.year, selected.month, selected.day);
        _lastPeriodSkipped = false;
      });
    }
  }

  Future<void> _quickLog({required bool periodStarted, DateTime? date}) async {
    final logDate = date ?? DateTime.now();
    var flow = periodStarted
        ? FlowLevel.medium
        : _entryFor(logDate)?.flow ?? FlowLevel.medium;
    final result = await showModalBottomSheet<FlowLevel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            12,
            24,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurfaceVariant
                          .withValues(alpha: .3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  periodStarted
                      ? 'Haid mulai · ${_dateLabel(logDate)}'
                      : 'Catatan · ${_dateLabel(logDate)}',
                  style: GoogleFonts.instrumentSerif(
                    fontStyle: FontStyle.italic,
                    fontSize: 26,
                    letterSpacing: -0.4,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pilih kondisi aliran. Kamu bisa mengubahnya nanti.',
                ),
                const SizedBox(height: 20),
                Builder(
                  builder: (context) {
                    final accent = _accentFor(context, _clay);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: FlowLevel.values.map((level) {
                            final selected = level == flow;
                            return ChoiceChip(
                              label: Text(level.label),
                              selected: selected,
                              onSelected: (_) =>
                                  setSheetState(() => flow = level),
                              selectedColor: accent.withValues(alpha: .16),
                              side: BorderSide(
                                color: selected
                                    ? accent
                                    : Theme.of(context)
                                          .colorScheme
                                          .outlineVariant,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: .08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: accent.withValues(alpha: .3),
                            ),
                          ),
                          child: Text(
                            'Akan disimpan: ${_dateLabel(logDate)} · Aliran ${flow.label}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, flow),
                    child: const Text('Simpan catatan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result == null) return;
    final today = DateTime(logDate.year, logDate.month, logDate.day);
    final undoSnapshot = await widget.repository.captureFlowUndo(today);
    try {
      await widget.repository.saveFlow(today, result.index);
    } catch (_) {
      if (mounted) _message('Catatan belum tersimpan. Coba lagi.');
      return;
    }
    setState(() {
      _entries.removeWhere((entry) => _sameDay(entry.date, today));
      _entries.add(FlowEntry(date: today, flow: result));
      if (result != FlowLevel.none && (date != null || periodStarted)) {
        _lastPeriod = today;
      }
    });
    await _refreshCycleData();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        content: const Text('Tersimpan di perangkat'),
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: () => unawaited(_undoQuickLog(today, undoSnapshot)),
        ),
      ),
    );
  }

  Future<void> _undoQuickLog(DateTime date, FlowUndoSnapshot snapshot) async {
    try {
      await widget.repository.undoFlow(date, snapshot);
      final flows = await widget.repository.loadFlows();
      if (!mounted) return;
      setState(() {
        _entries
          ..clear()
          ..addAll(
            flows.map(
              (entry) => FlowEntry(
                date: entry.date,
                flow: FlowLevel
                    .values[entry.level.clamp(0, FlowLevel.values.length - 1)],
              ),
            ),
          );
      });
      await _refreshCycleData();
      if (mounted) _message('Perubahan dikembalikan');
    } catch (_) {
      if (mounted) _message('Belum bisa mengurungkan perubahan.');
    }
  }

  Future<void> _refreshCycleData() async {
    final cycles = await widget.repository.loadPredictionCycles();
    final latestStart = await widget.repository.loadLatestCycleStart();
    final statistics = await widget.repository.loadStatistics();
    if (!mounted) return;
    setState(() {
      _predictionCycles = cycles;
      _lastPeriod = latestStart;
      _statistics = statistics;
    });
    unawaited(_updateHomeWidget());
  }

  Future<void> _updateHomeWidget() async {
    try {
      final prediction = _prediction;
      final estimate = _lastPeriod == null
          ? null
          : PregnancyEstimate(lmp: _lastPeriod!, today: DateTime.now());
      await HomeWidget.saveWidgetData<String>('title', 'Siklus');
      await HomeWidget.saveWidgetData<String>(
        'subtitle',
        buildWidgetSubtitle(
          reproductiveMode: _reproductiveMode,
          nextPeriodLabel: prediction.start == null
              ? null
              : _dateLabel(prediction.start!),
          pregnancyWeeks: estimate?.displayWeeks,
        ),
      );
      await HomeWidget.updateWidget(
        name: 'HomeWidgetProvider',
        androidName: 'HomeWidgetProvider',
        iOSName: 'HomeWidgetProvider',
      );
    } catch (_) {
      // ponytail: widget home kozmetik — push terbaik-saja, tanpa error UI
    }
  }

  void openTodayLog() {
    setState(() => _tab = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fullLog(DateTime.now());
    });
  }

  Future<void> _updateTheme(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    try {
      await widget.repository.saveThemeMode(value);
      if (mounted) widget.onThemeModeChanged?.call(mode);
    } catch (_) {
      if (mounted) _message('Tema belum bisa disimpan.');
    }
  }

  String get _reproductiveModeLabel => switch (_reproductiveMode) {
    'pregnant' => 'Hamil',
    'perimenopause' => 'Perimenopause',
    _ => 'Standar',
  };

  Future<void> _updateReproductiveMode(String mode) async {
    try {
      await widget.repository.saveReproductiveMode(mode);
      if (mounted) setState(() => _reproductiveMode = mode);
      unawaited(_updateHomeWidget());
    } catch (_) {
      if (mounted) _message('Mode belum bisa disimpan.');
    }
  }

  void _pickReproductiveMode() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Mode reproduksi')),
            ListTile(
              leading: const Icon(Icons.repeat),
              title: const Text('Standar'),
              onTap: () {
                unawaited(_updateReproductiveMode('standard'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.child_care_outlined),
              title: const Text('Hamil'),
              onTap: () {
                unawaited(_updateReproductiveMode('pregnant'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.wb_sunny_outlined),
              title: const Text('Perimenopause'),
              onTap: () {
                unawaited(_updateReproductiveMode('perimenopause'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  PredictionResult get _prediction => PredictionEngine.predict(
    cycles: _predictionCycles,
    profileAverageLength: _cycleLength,
  );

  FlowEntry? get _todayEntry {
    final today = DateTime.now();
    for (final entry in _entries.reversed) {
      if (_sameDay(entry.date, today)) return entry;
    }
    return null;
  }

  FlowEntry? _entryFor(DateTime date) {
    for (final entry in _entries.reversed) {
      if (_sameDay(entry.date, date)) return entry;
    }
    return null;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _message(String value) =>
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(value)));

  @override
  Widget build(BuildContext context) {
    if (!_restored) return _splash();
    if (!_onboarded && _onboardingStep >= 0) return _onboarding();
    if (!_onboarded) return _welcome();
    return _appShell();
  }

  Widget _splash() => const Scaffold(
    body: Center(child: CircularProgressIndicator()),
  );

  Widget _welcome() => Scaffold(
    body: SafeArea(
      child: _wallpaper(
        context,
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 36, 28, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              _reveal(
                0,
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF8FA9C6), Color(0xFFC2D4EA)],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8FA9C6).withValues(alpha: 0.38),
                        blurRadius: 34,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.water_drop_outlined,
                    color: Colors.white,
                    size: 46,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              _reveal(
                1,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Siklusmu,',
                      style: GoogleFonts.instrumentSerif(
                        fontStyle: FontStyle.italic,
                        fontSize: 50,
                        height: 1.05,
                        letterSpacing: -1,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      'lebih tenang.',
                      style: GoogleFonts.instrumentSerif(
                        fontStyle: FontStyle.italic,
                        fontSize: 50,
                        height: 1.05,
                        letterSpacing: -1,
                        color: _accentFor(context, _clay),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _reveal(
                2,
                Text(
                  'Perkiraan akurat, catat 2 ketukan, privat di perangkat.',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                ),
              ),
              const SizedBox(height: 30),
              _reveal(
                3,
                const _InfoLine(
                  icon: Icons.lock_outline,
                  text: 'Siklusmu tersimpan di perangkatmu.',
                ),
              ),
              const SizedBox(height: 14),
              _reveal(
                4,
                const _InfoLine(
                  icon: Icons.cloud_off_outlined,
                  text: 'Tanpa akun, cloud, atau iklan.',
                ),
              ),
              const Spacer(),
              _reveal(
                5,
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            _accentFor(context, _clay),
                            Color.lerp(
                              _accentFor(context, _clay),
                              Colors.black,
                              0.22,
                            )!,
                          ],
                        ),
                      ),
                      child: FilledButton(
                        onPressed: () =>
                            setState(() => _onboardingStep = 1),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                        child: const Text(
                          'Mulai tanpa akun',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Perkiraan siklus bukan diagnosis atau kontrasepsi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _onboarding() {
    final titles = {
      1: 'Tahun lahir (opsional)',
      2: 'Pola siklusmu',
      3: 'Lama haid',
      4: 'Haid terakhir',
      5: 'Periksa dulu',
    };
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _backOnboarding,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          'Langkah $_onboardingStep dari 5',
          style: const TextStyle(fontSize: 14),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value: _onboardingStep / 5,
                minHeight: 5,
                borderRadius: BorderRadius.circular(8),
                color: Theme.of(context).colorScheme.primary,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              ),
              const SizedBox(height: 26),
              Text(
                titles[_onboardingStep]!,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                _onboardingDescription,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 28),
              Expanded(child: _onboardingFields()),
              if (_onboardingStep == 1)
                TextButton(
                  onPressed: _nextOnboarding,
                  child: const SizedBox(
                    width: double.infinity,
                    child: Center(child: Text('Lewati')),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _nextOnboarding,
                  child: Text(
                    _onboardingStep == 5 ? 'Masuk ke Siklus' : 'Lanjut',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _onboardingDescription => switch (_onboardingStep) {
    1 => 'Kami hanya memakai tahun lahir untuk konteks. Kamu bisa melewati langkah ini.',
    2 => 'Kalau belum tahu rata-ratanya, kamu bisa mulai dari perkiraan umum.',
    3 => 'Masukkan rata-rata jumlah hari haid berlangsung.',
    4 => 'Tanggal ini membantu membuat perkiraan awal. Kamu bisa melewatinya.',
    _ => 'Prediksi adalah perkiraan berdasarkan data yang kamu masukkan dan bisa berbeda tiap orang.',
  };

  Widget _onboardingFields() => switch (_onboardingStep) {
    1 => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          initialValue: _birthYear?.toString(),
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Tahun lahir',
            hintText: 'Contoh: 1998',
          ),
          onChanged: (value) => _birthYear = int.tryParse(value),
        ),
      ],
    ),
    2 => _numberPicker(
      label: 'Rata-rata panjang siklus',
      value: _cycleLength,
      suffix: 'hari',
      min: 15,
      max: 90,
      onChanged: (value) => setState(() => _cycleLength = value),
    ),
    3 => _numberPicker(
      label: 'Rata-rata lama haid',
      value: _periodLength,
      suffix: 'hari',
      min: 1,
      max: 14,
      onChanged: (value) => setState(() => _periodLength = value),
    ),
    4 => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          onPressed: _pickLastPeriod,
          icon: const Icon(Icons.calendar_month_outlined),
          label: Text(
            _lastPeriod == null ? 'Pilih tanggal' : _dateLabel(_lastPeriod!),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() {
            _lastPeriod = null;
            _lastPeriodSkipped = true;
          }),
          child: Text(
            _lastPeriodSkipped ? 'Belum ingat · dipilih' : 'Belum ingat',
          ),
        ),
      ],
    ),
    _ => _GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SummaryLine(label: 'Panjang siklus', value: '$_cycleLength hari'),
            const Divider(height: 24),
            _SummaryLine(label: 'Lama haid', value: '$_periodLength hari'),
            const Divider(height: 24),
            _SummaryLine(
              label: 'Haid terakhir',
              value: _lastPeriod == null
                  ? 'Belum diingat'
                  : _dateLabel(_lastPeriod!),
            ),
            const SizedBox(height: 20),
            Text(
              'Siklus memberi perkiraan, bukan kepastian medis. Informasi ini bukan kontrasepsi atau diagnosis.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    ),
  };

  Widget _numberPicker({
    required String label,
    required int value,
    required String suffix,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) => _GlassCard(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 18),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: value > min ? () => onChanged(value - 1) : null,
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '$value $suffix',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              IconButton.filledTonal(
                onPressed: value < max ? () => onChanged(value + 1) : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          Text(
            'Rentang yang didukung: $min–$max hari',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _appShell() {
    final labels = ['Ringkasan', 'Kalender', 'Statistik', 'Atur'];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          labels[_tab],
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Icon(
              Icons.shield_outlined,
              color: _sage,
              semanticLabel: 'Privasi aktif',
            ),
          ),
        ],
      ),
      body: _wallpaper(
        context,
        IndexedStack(
          index: _tab,
          children: [
            _todayPage(),
            _calendarPage(),
            _statisticsPage(),
            _settingsPage(),
          ],
        ),
      ),
      bottomNavigationBar: _GlassTabBar(
        index: _tab,
        onChanged: (index) => setState(() => _tab = index),
      ),
    );
  }

  Widget _todayPage() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
    children: [
      _reveal(
        0,
        Text(
          _greeting,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
      const SizedBox(height: 4),
      _reveal(
        1,
        Text(
          _dateLabel(DateTime.now()),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
      const SizedBox(height: 20),
      _reveal(2, _cycleHero()),
      if (_reproductiveMode != 'pregnant') ...[
        const SizedBox(height: 14),
        _reveal(3, _predictionCard()),
        const SizedBox(height: 18),
      ],
      _reveal(
        4,
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: () => _quickLog(periodStarted: false),
            icon: const Icon(Icons.edit_calendar_outlined),
            label: Text(
              _todayEntry == null
                  ? 'Catat hari ini'
                  : 'Ubah aliran · ${_todayEntry!.flow.label}',
            ),
          ),
        ),
      ),
      if (_reproductiveMode != 'pregnant') ...[
        const SizedBox(height: 10),
        _reveal(
          5,
          OutlinedButton.icon(
            onPressed: () => _quickLog(periodStarted: true),
            icon: _PulseIcon(
              icon: Icons.water_drop_outlined,
              color: _accentFor(context, _clay),
            ),
            label: const Text('Haid mulai'),
          ),
        ),
      ],
      _reveal(
        6,
        TextButton.icon(
          onPressed: () => _fullLog(DateTime.now()),
          icon: const Icon(Icons.notes_outlined),
          label: const Text('Catatan lengkap'),
        ),
      ),
      const SizedBox(height: 14),
      _reveal(7, _summaryCard()),
      if (_todayEntry != null) ...[
        const SizedBox(height: 14),
        _reveal(8, _todaySummary(_todayEntry!)),
      ],
      const SizedBox(height: 12),
      _reveal(9, _privacyCard()),
    ],
  );

  Future<void> _fullLog(DateTime date) async {
    final existingLog = await widget.repository.loadDailyLog(date);
    if (!mounted) return;
    final saved = await showFullLogSheet(
      context,
      date: date,
      initialFlow: _entryFor(date)?.flow.index ?? 0,
      initialLog: existingLog,
      onSave: widget.repository.saveDailyLog,
    );
    if (!mounted || saved != true) return;
    final flows = await widget.repository.loadFlows();
    setState(() {
      _entries
        ..clear()
        ..addAll(
          flows.map(
            (entry) => FlowEntry(
              date: entry.date,
              flow: FlowLevel
                  .values[entry.level.clamp(0, FlowLevel.values.length - 1)],
            ),
          ),
        );
    });
    await _refreshCycleData();
    _message('Tersimpan di perangkat');
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  Widget _cycleHero() {
    if (_reproductiveMode == 'pregnant') return _pregnancyHero();
    if (_reproductiveMode == 'perimenopause') return _perimenopauseHero();
    final start = _lastPeriod;
    final day = start == null
        ? null
        : DateTime.now().difference(start).inDays + 1;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final phaseColor = day == null ? _sage : _phaseColor(day, isDark);
    return _GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? _blueDark.withValues(alpha: .16)
                          : const Color(0xFFCBE2F8),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      'SIKLUS SAAT INI',
                      style: TextStyle(
                        color: isDark ? _blueDark : const Color(0xFF12456B),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .7,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    day == null
                        ? 'Belum ada catatan'
                        : 'Hari ke-$day dari ±$_cycleLength hari',
                    style: GoogleFonts.instrumentSerif(
                      textStyle: Theme.of(context).textTheme.headlineSmall,
                      fontStyle: FontStyle.italic,
                      letterSpacing: -.2,
                      color: isDark ? _darkText : _ink,
                    ),
                  ),
                  const SizedBox(height: 5),
                  if (day == null)
                    Text(
                      'Mulai dari catatan haid pertamamu',
                      style: TextStyle(
                        color: isDark
                            ? _darkMuted
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: .07)
                            : Colors.white.withValues(alpha: .75),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: phaseColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            _phaseLabel(day),
                            style: TextStyle(
                              color: phaseColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (day != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _phaseExplanation(day),
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? _darkMuted
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: isDark
                    ? _blueDark.withValues(alpha: .18)
                    : const Color(0xFFCBE2F8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.spa_outlined,
                size: 30,
                color: isDark ? _blueDark : _blue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard() {
    final start = _lastPeriod;
    final day =
        start == null ? null : DateTime.now().difference(start).inDays + 1;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = day == null ? _sage : _phaseColor(day, isDark);
    return _GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: accent.withValues(alpha: .15),
              child: Icon(Icons.spa_outlined, color: accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fase saat ini',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    day == null ? 'Menunggu catatan pertama' : _phaseLabel(day),
                    style: GoogleFonts.instrumentSerif(
                      textStyle: Theme.of(context).textTheme.titleLarge,
                      fontStyle: FontStyle.italic,
                      letterSpacing: -.2,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    day == null
                        ? 'Catat haid pertamamu untuk melihat fase siklus.'
                        : 'Hari ke-$day · ${_phaseExplanation(day)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _phaseLabel(int day) {
    if (day <= _periodLength) return 'Fase menstruasi';
    final ovulation = _cycleLength - 14;
    if (ovulation >= 6 && day >= ovulation - 4 && day <= ovulation + 1) {
      return 'Fase subur · perkiraan';
    }
    if (day > ovulation + 1) return 'Pasca ovulasi';
    return 'Pra-ovulasi';
  }

  Color _phaseColor(int day, bool isDark) {
    if (day <= _periodLength) return isDark ? _softCoral : _clay;
    final ovulation = _cycleLength - 14;
    if (ovulation >= 6 && day >= ovulation - 4 && day <= ovulation + 1) {
      return isDark ? _fertileDark : _fertile;
    }
    if (day > ovulation + 1) return isDark ? _lutealDark : _luteal;
    return isDark ? const Color(0xFFA9C6B0) : _sage;
  }

  String _phaseExplanation(int day) {
    if (day <= _periodLength) return 'Haid sedang berjalan. Istirahat cukup ya.';
    final ovulation = _cycleLength - 14;
    if (ovulation >= 6 && day >= ovulation - 4 && day <= ovulation + 1) {
      return 'Peluang konsepsi paling tinggi dalam beberapa hari ke depan.';
    }
    if (day > ovulation + 1) return 'Sel telur telah lepas; fase ini berlangsung sekitar dua minggu.';
    return 'Tubuh sedang mempersiapkan sel telur.';
  }

  Widget _pregnancyHero() {
    final lmp = _lastPeriod;
    final estimate = lmp == null
        ? null
        : PregnancyEstimate(lmp: lmp, today: DateTime.now());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return _GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? _blueDark.withValues(alpha: .16)
                          : const Color(0xFFCBE2F8),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      'HAMIL',
                      style: TextStyle(
                        color: isDark ? _blueDark : const Color(0xFF12456B),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .7,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    estimate == null
                        ? 'Belum ada tanggal haid terakhir'
                        : 'Minggu ke-${estimate.displayWeeks} · Trimester ${estimate.trimester}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: isDark ? _darkText : _ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    estimate == null
                        ? 'Tambahkan tanggal haid terakhir untuk melihat perkiraan usia kehamilan.'
                        : 'Perkiraan lahir: ${_dateLabel(estimate.dueDate)}'
                              '${estimate.overdue ? ' · Lewat perkiraan — hubungi tenaga kesehatan' : ''}',
                    style: TextStyle(
                      color: isDark
                          ? _darkMuted
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Perkiraan dari tanggal haid terakhir, bukan jaminan.',
                    style: TextStyle(
                      color: isDark
                          ? _darkMuted
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: isDark
                    ? _blueDark.withValues(alpha: .18)
                    : const Color(0xFFCBE2F8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.child_care_outlined,
                size: 30,
                color: isDark ? _blueDark : _blue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _perimenopauseHero() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark
        ? _darkMuted
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return _GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? _blueDark.withValues(alpha: .16)
                          : const Color(0xFFCBE2F8),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      'PERIMENOPAUSE',
                      style: TextStyle(
                        color: isDark ? _blueDark : const Color(0xFF12456B),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .7,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Catat terus, siklus bisa berubah',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: isDark ? _darkText : _ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Saat perimenopause, siklus sering tidak teratur dan gejala bisa berubah tiap bulan. Terus catat haid dan gejalamu — datanya berguna saat konsultasi.',
                    style: TextStyle(color: muted, height: 1.4),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Panduan umum, bukan diagnosis. Bicarakan dengan tenaga kesehatan bila khawatir.',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: isDark
                    ? _blueDark.withValues(alpha: .18)
                    : const Color(0xFFCBE2F8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wb_sunny_outlined,
                size: 30,
                color: isDark ? _blueDark : _blue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _predictionCard() {
    final prediction = _prediction;
    final hasPrediction = prediction.start != null && prediction.end != null;
    final confidenceLabel = switch (prediction.confidence) {
      PredictionConfidence.high => 'Keyakinan data lebih tinggi',
      PredictionConfidence.medium => 'Keyakinan data sedang',
      PredictionConfidence.low => 'Keyakinan data rendah',
      PredictionConfidence.none => 'Belum ada data siklus lengkap',
    };
    // Countdown
    String? countdown;
    if (hasPrediction && _lastPeriod != null) {
      final daysUntil = prediction.start!.difference(DateTime.now()).inDays;
      if (daysUntil > 0) {
        countdown = 'Haid diperkirakan dalam $daysUntil hari';
      } else if (daysUntil == 0) {
        countdown = 'Haid diperkirakan hari ini';
      } else {
        countdown = 'Haid diperkirakan ${-daysUntil} hari yang lalu';
      }
    }
    // Fertile window
    String? fertileWindow;
    if (_lastPeriod != null && _reproductiveMode != 'pregnant') {
      final ovulation = _cycleLength - 14;
      if (ovulation >= 6) {
        final fStart = _lastPeriod!.add(Duration(days: ovulation - 4));
        final fEnd = _lastPeriod!.add(Duration(days: ovulation + 1));
        fertileWindow =
            'Masa subur: ${_dateLabel(fStart)} – ${_dateLabel(fEnd)} (perkiraan)';
      }
    }
    return _GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome_outlined,
                  color: _accentFor(context, _blue),
                ),
                const SizedBox(width: 8),
                Text(
                  'Perkiraan berikutnya',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (countdown != null) ...[
              Text(
                countdown,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: _accentFor(context, _clay),
                ),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              hasPrediction
                  ? '${_dateLabel(prediction.start!)} – ${_dateLabel(prediction.end!)}'
                  : 'Belum cukup data',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (fertileWindow != null) ...[
              const SizedBox(height: 6),
              Text(
                fertileWindow,
                style: TextStyle(
                  color: _accentFor(context, _fertile),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              '$confidenceLabel. ${prediction.explanation}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Perkiraan bisa berbeda tiap orang. Bukan diagnosis atau kontrasepsi.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _todaySummary(FlowEntry entry) => _GlassCard(
    child: InkWell(
      onTap: () => _quickLog(periodStarted: false),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: _accentFor(
                context,
                _clay,
              ).withValues(alpha: .16),
              child: Icon(
                Icons.water_drop_outlined,
                color: _accentFor(context, _clay),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Catatan hari ini',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    entry.flow.label,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.check_circle, color: _accentFor(context, _sage)),
          ],
        ),
      ),
    ),
  );

  Future<void> _showDateDetail(DateTime date) async {
    final entry = _entryFor(date);
    final log = await widget.repository.loadDailyLog(date);
    final prediction = _prediction;
    final now = DateTime.now();
    final isFuture = DateTime(
      date.year,
      date.month,
      date.day,
    ).isAfter(DateTime(now.year, now.month, now.day));
    final calendarState = CalendarDayStateResolver.resolve(
      date: date,
      today: now,
      hasActualPeriod: entry != null && entry.flow != FlowLevel.none,
      predictionStart: prediction.start,
      predictionEnd: prediction.end,
    );
    if (!mounted) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _dateLabel(date),
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(switch (calendarState) {
              CalendarDayState.history => 'Riwayat haid tercatat',
              CalendarDayState.ongoing => 'Sedang haid',
              CalendarDayState.upcoming => 'Perkiraan haid akan datang',
              CalendarDayState.fertile => 'Masa subur (perkiraan)',
              CalendarDayState.none =>
                entry == null
                    ? 'Belum ada catatan'
                    : 'Aliran: ${entry.flow.label}',
            }),
            if (entry != null && entry.flow != FlowLevel.none) ...[
              const SizedBox(height: 4),
              Text('Aliran: ${entry.flow.label}'),
            ],
            if (log != null) ...[
              if (log.symptoms.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Gejala: ${log.symptoms.map((s) => symptomCatalog[s] ?? s).join(', ')}',
                ),
              ],
              if (log.sleepHours != null) ...[
                const SizedBox(height: 4),
                Text('Tidur: ${log.sleepHours!.toStringAsFixed(1)} jam'),
              ],
              if (log.weightKg != null) ...[
                const SizedBox(height: 4),
                Text('Berat: ${log.weightKg!.toStringAsFixed(1)} kg'),
              ],
              if (log.activityMinutes != null) ...[
                const SizedBox(height: 4),
                Text('Aktivitas: ${log.activityMinutes} menit'),
              ],
              if (log.notes != null && log.notes!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Catatan: ${log.notes}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
            if (calendarState == CalendarDayState.upcoming) ...[
              const SizedBox(height: 8),
              const Text('Tanggal ini berada dalam rentang perkiraan haid.'),
              Text(
                prediction.explanation,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (isFuture) ...[
              const SizedBox(height: 16),
              const Text(
                'Catatan untuk tanggal ini bisa dibuat saat harinya tiba.',
              ),
            ] else ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(sheetContext, 'quick'),
                  icon: const Icon(Icons.water_drop_outlined),
                  label: Text(entry == null ? 'Catat aliran' : 'Ubah aliran'),
                ),
              ),
              TextButton.icon(
                onPressed: () => Navigator.pop(sheetContext, 'full'),
                icon: const Icon(Icons.notes_outlined),
                label: const Text('Buka catatan lengkap'),
              ),
            ],
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'quick') await _quickLog(periodStarted: false, date: date);
    if (action == 'full') await _fullLog(date);
  }

  Widget _privacyCard() => _GlassCard(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline, color: _accentFor(context, _sage)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privasi kamu penting',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text(
                  'Data yang kamu catat diproses di perangkat ini.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _calendarPage() {
    final today = DateTime.now();
    final month = _calendarMonth;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final historyColor = isDark ? const Color(0xFFD9B4C1) : const Color(0xFFC5898E);
    final ongoingColor = isDark ? _softCoral : _clay;
    final predictedColor = isDark ? const Color(0xFFA9C6B0) : _sage;
    final fertileColor = isDark ? _blueDark : _blue;
    final calendarText = isDark ? _darkText : _ink;
    final calendarMuted = isDark
        ? _darkMuted
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final offset = (firstDay.weekday + 6) % 7;
    final cells = <int?>[
      ...List<int?>.filled(offset, null),
      ...List.generate(daysInMonth, (index) => index + 1),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Bulan sebelumnya',
              onPressed: () => setState(
                () => _calendarMonth = DateTime(month.year, month.month - 1),
              ),
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              '${_monthName(month.month)} ${month.year}',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            IconButton(
              tooltip: 'Bulan berikutnya',
              onPressed: () => setState(
                () => _calendarMonth = DateTime(month.year, month.month + 1),
              ),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => setState(() {
              _calendarMonth = DateTime(today.year, today.month);
              _selectedDate = DateTime(today.year, today.month, today.day);
            }),
            child: const Text('Hari ini'),
          ),
        ),
        const SizedBox(height: 12),
        _GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: ['S', 'S', 'R', 'K', 'J', 'S', 'M']
                      .map(
                        (d) => Expanded(
                          child: Center(
                            child: Text(
                              d,
                              style: TextStyle(
                                color: calendarMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                ...List.generate(
                  cells.length ~/ 7,
                  (week) => Row(
                    children: List.generate(7, (weekday) {
                      final day = cells[week * 7 + weekday];
                      final hasActualPeriod =
                          day != null &&
                          _entries.any(
                            (entry) =>
                                entry.flow != FlowLevel.none &&
                                entry.date.year == month.year &&
                                entry.date.month == month.month &&
                                entry.date.day == day,
                          );
                      final prediction = _prediction;
                      final date = day == null
                          ? null
                          : DateTime(month.year, month.month, day);
                      // Fertile window: ovulation = cycleLength - 14, window -4..+1
                      DateTime? fertileStart;
                      DateTime? fertileEnd;
                      if (_lastPeriod != null && _reproductiveMode != 'pregnant') {
                        final ovulation = _cycleLength - 14;
                        if (ovulation >= 6) {
                          fertileStart = _lastPeriod!.add(Duration(days: ovulation - 4));
                          fertileEnd = _lastPeriod!.add(Duration(days: ovulation + 1));
                        }
                      }
                      final state = date == null
                          ? CalendarDayState.none
                          : CalendarDayStateResolver.resolve(
                              date: date,
                              today: today,
                              hasActualPeriod: hasActualPeriod,
                              predictionStart: prediction.start,
                              predictionEnd: prediction.end,
                              fertileStart: fertileStart,
                              fertileEnd: fertileEnd,
                            );
                      final isToday = date != null && _sameDay(date, today);
                      final isSelected =
                          day != null &&
                          _sameDay(
                            _selectedDate,
                            DateTime(month.year, month.month, day),
                          );
                      return Expanded(
                        child: SizedBox(
                          height: 48,
                          child: day == null
                              ? const SizedBox.shrink()
                              : InkWell(
                                  customBorder: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(12),
                                    ),
                                  ),
                                  onTap: () {
                                    final selected = DateTime(
                                      month.year,
                                      month.month,
                                      day,
                                    );
                                    setState(() => _selectedDate = selected);
                                    _showDateDetail(selected);
                                  },
                                  child: Semantics(
                                    label:
                                        '$day ${_monthName(month.month)}${switch (state) {
                                          CalendarDayState.history => ', riwayat haid',
                                          CalendarDayState.ongoing => ', sedang haid',
                                          CalendarDayState.upcoming => ', perkiraan haid datang',
                                          CalendarDayState.fertile => ', masa subur',
                                          CalendarDayState.none => '',
                                        }}${isToday ? ', hari ini' : ''}',
                                    button: true,
                                    child: Center(
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: switch (state) {
                                            CalendarDayState.history =>
                                              historyColor.withValues(
                                                alpha: isDark ? .30 : .16,
                                              ),
                                            CalendarDayState.ongoing =>
                                              ongoingColor.withValues(
                                                alpha: isDark ? .40 : .24,
                                              ),
                                            CalendarDayState.upcoming =>
                                              predictedColor.withValues(
                                                alpha: isDark ? .18 : .12,
                                              ),
                                            CalendarDayState.fertile =>
                                              fertileColor.withValues(
                                                alpha: isDark ? .18 : .12,
                                              ),
                                            CalendarDayState.none =>
                                               Colors.transparent,
                                           },
                                           borderRadius: BorderRadius.circular(12),
                                           border:
                                              isToday ||
                                                  isSelected ||
                                                  state ==
                                                      CalendarDayState.upcoming ||
                                                  state ==
                                                      CalendarDayState.fertile
                                              ? Border.all(
                                                  color: switch (state) {
                                                    CalendarDayState.history =>
                                                      historyColor,
                                                    CalendarDayState.ongoing =>
                                                      ongoingColor,
                                                    CalendarDayState.upcoming =>
                                                      predictedColor,
                                                    CalendarDayState.fertile =>
                                                      fertileColor,
                                                    CalendarDayState.none =>
                                                      calendarText,
                                                  },
                                                  width:
                                                      state ==
                                                          CalendarDayState
                                                              .ongoing
                                                      ? 2.5
                                                      : 1.5,
                                                )
                                              : null,
                                        ),
                                        child: Center(
                                          child: Text(
                                            '$day',
                                            style: TextStyle(
                                              color: switch (state) {
                                                CalendarDayState.history =>
                                                  historyColor,
                                                CalendarDayState.ongoing =>
                                                  ongoingColor,
                                                CalendarDayState.upcoming =>
                                                  predictedColor,
                                                CalendarDayState.fertile =>
                                                  fertileColor,
                                                CalendarDayState.none =>
                                                  calendarText,
                                              },
                                              fontWeight:
                                                  isToday ||
                                                      state !=
                                                          CalendarDayState.none
                                                  ? FontWeight.w700
                                                  : FontWeight.normal,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        _LegendDot(color: historyColor, label: 'Riwayat haid'),
        const SizedBox(height: 8),
        _LegendDot(color: ongoingColor, label: 'Sedang haid'),
        const SizedBox(height: 8),
        _LegendDot(color: predictedColor, label: 'Perkiraan haid datang'),
        const SizedBox(height: 8),
        _LegendDot(color: fertileColor, label: 'Masa subur'),
        const SizedBox(height: 8),
        _LegendDot(color: calendarText, label: 'Hari ini'),
        const SizedBox(height: 24),
        if (_entries.isEmpty)
          _GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                'Belum ada catatan. Catatan harianmu akan muncul di kalender ini.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _statisticsPage() {
    final cycleLengths = _statistics.cycleLengths.length <= _statisticsRange
        ? _statistics.cycleLengths
        : _statistics.cycleLengths.sublist(
            _statistics.cycleLengths.length - _statisticsRange,
          );
    final periodLengths = _statistics.periodLengths.length <= _statisticsRange
        ? _statistics.periodLengths
        : _statistics.periodLengths.sublist(
            _statistics.periodLengths.length - _statisticsRange,
          );
    final average = cycleLengths.isEmpty
        ? _cycleLength
        : (cycleLengths.reduce((a, b) => a + b) / cycleLengths.length).round();
    final averagePeriod = periodLengths.isEmpty
        ? _periodLength
        : (periodLengths.reduce((a, b) => a + b) / periodLengths.length)
              .round();
    final symptoms = _statistics.symptomCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Pola yang tercatat',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Ringkasan berdasarkan catatanmu, tanpa penilaian.',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          children: [3, 6, 12]
              .map(
                (range) => ChoiceChip(
                  label: Text('$range siklus'),
                  selected: _statisticsRange == range,
                  onSelected: (_) => setState(() => _statisticsRange = range),
                ),
              )
              .toList(growable: false),
        ),
        const SizedBox(height: 14),
        if (_statistics.recordedDays == 0)
          _GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.monitor_heart_outlined,
                    size: 44,
                    color: _accentFor(context, _sage),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Belum ada data',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Catat haidmu beberapa hari dulu. Rata-rata, grafik, dan tren akan muncul di sini otomatis.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          _statCard(
            'Rata-rata panjang siklus',
            '$average hari',
            Icons.loop_rounded,
            _accentFor(context, _blue),
          ),
          const SizedBox(height: 12),
          _statCard(
            'Rata-rata lama haid',
            '$averagePeriod hari',
            Icons.water_drop_outlined,
            _accentFor(context, _clay),
          ),
          const SizedBox(height: 12),
          _statCard(
            'Hari tercatat',
            '${_statistics.recordedDays}',
            Icons.edit_calendar_outlined,
            _accentFor(context, _sage),
          ),
        ],
        const SizedBox(height: 18),
        if (cycleLengths.isNotEmpty)
          _statCard(
            'Siklus terpendek',
            '${cycleLengths.reduce((a, b) => a < b ? a : b)} hari',
            Icons.south_rounded,
            _accentFor(context, _sage),
          ),
        if (cycleLengths.isNotEmpty)
          _statCard(
            'Siklus terpanjang',
            '${cycleLengths.reduce((a, b) => a > b ? a : b)} hari',
            Icons.north_rounded,
            _accentFor(context, _sage),
          ),
        _GlassCard(
          child: Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              cycleLengths.length < 2
                  ? 'Belum cukup data untuk melihat variasi dan tren. Terus catat jika kamu mau; tidak apa-apa jika ada hari yang terlewat.'
                  : 'Variasi panjang siklus pada rentang ini: ${cycleLengths.reduce((a, b) => a > b ? a : b) - cycleLengths.reduce((a, b) => a < b ? a : b)} hari.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
        ),
        if (cycleLengths.length >= 2) ...[
          const SizedBox(height: 12),
          _GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detail siklus',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rata-rata pada rentang ini: $average hari',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Table(
                    columnWidths: const {
                      0: FlexColumnWidth(0.8),
                      1: FlexColumnWidth(1.4),
                      2: FlexColumnWidth(1.1),
                    },
                    children: [
                      TableRow(
                        children: [
                          _tableHeader(context, 'Siklus'),
                          _tableHeader(context, 'Hari'),
                          _tableHeader(context, 'Δ rata-rata'),
                        ],
                      ),
                      for (var i = 0; i < cycleLengths.length; i++)
                        TableRow(
                          children: [
                            _tableCell(context, '#${i + 1}'),
                            _tableCell(context, '${cycleLengths[i]}'),
                            _tableCell(
                              context,
                              switch (cycleLengths[i] - average) {
                                0 => '±0',
                                var d when d > 0 => '+$d',
                                var d => '$d',
                              },
                              accent: (cycleLengths[i] - average) == 0
                                  ? null
                                  : _accentFor(context, _sage),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        if (cycleLengths.length >= 3) ...[
          const SizedBox(height: 12),
          // Bar chart
          _GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Panjang siklus',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 80,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final len in cycleLengths)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    '$len',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    height: (len / 40 * 56).clamp(4, 56),
                                    decoration: BoxDecoration(
                                      color: _accentFor(context, _sage),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Accuracy (MAE)
          Builder(builder: (context) {
            if (cycleLengths.length < 3) return const SizedBox.shrink();
            double sumAbsErr = 0;
            int errCount = 0;
            for (var i = 1; i < cycleLengths.length; i++) {
              final meanPrev = cycleLengths
                  .sublist(0, i)
                  .reduce((a, b) => a + b) / i;
              sumAbsErr += (cycleLengths[i] - meanPrev).abs();
              errCount++;
            }
            final mae = (sumAbsErr / errCount).round();
            return _statCard(
              'Akurasi perkiraan',
              'meleset rata-rata ±$mae hari',
              Icons.track_changes_outlined,
              Theme.of(context).brightness == Brightness.dark
                  ? _warningDark
                  : _warning,
            );
          }),
          // Trend
          Builder(builder: (context) {
            if (cycleLengths.length < 3) return const SizedBox.shrink();
            final half = cycleLengths.length ~/ 2;
            final firstHalf = cycleLengths.sublist(0, half);
            final secondHalf = cycleLengths.sublist(cycleLengths.length - half);
            final avgFirst =
                firstHalf.reduce((a, b) => a + b) / firstHalf.length;
            final avgSecond =
                secondHalf.reduce((a, b) => a + b) / secondHalf.length;
            final diff = (avgSecond - avgFirst).round();
            final trend = diff > 1
                ? 'memanjang $diff hari'
                : diff < -1
                ? 'memendek ${-diff} hari'
                : 'stabil';
            return _statCard(
              'Tren siklus',
              'cenderung $trend',
              Icons.trending_up_rounded,
              _accentFor(context, _sage),
            );
          }),
        ],
        if (symptoms.isNotEmpty) ...[
          const SizedBox(height: 16),
          _symptomDonut(symptoms),
          const SizedBox(height: 16),
          Text(
            'Gejala yang paling sering dicatat',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final symptom in symptoms.take(5))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(symptomCatalog[symptom.key] ?? symptom.key),
              trailing: Text('${symptom.value} kali dari ${_statistics.recordedDays} hari tercatat'),
            ),
        ],
      ],
    );
  }

  Widget _symptomDonut(List<MapEntry<String, int>> symptoms) {
    const palette = [
      Color(0xFFBC7F6C),
      Color(0xFFAEC9EC),
      Color(0xFF73907B),
      Color(0xFF8D74B4),
      Color(0xFFE3C69B),
    ];
    final top = symptoms.take(5).toList();
    final total = top.fold<int>(0, (a, e) => a + e.value);
    return _GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            SizedBox(
              width: 110,
              height: 110,
              child: CustomPaint(
                painter: _DonutPainter([
                  for (var i = 0; i < top.length; i++)
                    _DonutSlice(top[i].value.toDouble(), palette[i]),
                ]),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                children: [
                  for (var i = 0; i < top.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: palette[i],
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              symptomCatalog[top[i].key] ?? top[i].key,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          Text(
                            '${(top[i].value / total * 100).round()}%',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tableHeader(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );

  Widget _tableCell(BuildContext context, String text, {Color? accent}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Text(
          text,
          style: GoogleFonts.instrumentSerif(
            fontStyle: FontStyle.italic,
            fontSize: 18,
            color: accent ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      );

  Widget _statCard(String label, String value, IconData icon, Color color) =>
      _GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: .12),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(label)),
              Text(
                value,
                style: GoogleFonts.instrumentSerif(
                  fontStyle: FontStyle.italic,
                  fontSize: 20,
                  letterSpacing: -.2,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _settingsPage() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Privasi dan preferensi',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 12),
      _settingTile(
        Icons.shield_outlined,
        'Pusat Privasi',
        'Cara data ditangani di perangkat',
      ),
      const SizedBox(height: 12),
      _settingTile(
        Icons.notifications_none,
        'Pengingat',
        _reminderEnabled
            ? 'Aktif · setiap hari pukul ${_reminderTime ?? '20:00'}'
            : 'Pengingat lokal nonaktif',
      ),
      const SizedBox(height: 12),
      _settingTile(
        Icons.file_upload_outlined,
        'Cadangkan data',
        'Ekspor terenkripsi',
      ),
      const SizedBox(height: 12),
      _settingTile(
        Icons.palette_outlined,
        'Tampilan',
        'Tema aplikasi',
      ),
      const SizedBox(height: 12),
      _settingTile(
        Icons.child_care_outlined,
        'Mode reproduksi',
        _reproductiveModeLabel,
      ),
      const SizedBox(height: 12),
      _settingTile(
        Icons.share_outlined,gas 
        'Bagikan ringkasan',
        'Untuk pasangan · hanya baca',
      ),
      if (kDebugMode) ...[
        const SizedBox(height: 12),
        _settingTile(
          Icons.science_outlined,
          'Muat contoh data',
          'Isi 6 siklus demo di perangkat ini',
        ),
      ],
      const SizedBox(height: 20),
      _GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Data di perangkat ini',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Database terenkripsi tersimpan lokal. Tidak ada akun atau sinkronisasi cloud.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _confirmDeleteAll,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus semua data'),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        'Versi 1.0.0 · Siklus',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 12,
        ),
      ),
    ],
  );

  Widget _settingTile(IconData icon, String title, String subtitle) => _GlassCard(
    child: ListTile(
      leading: Icon(icon, color: _accentFor(context, _clay)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        if (title == 'Pusat Privasi') {
          showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Pusat Privasi'),
              content: const Text(
                'Data disimpan di perangkat dalam database terenkripsi. Tidak ada akun, analytics, iklan, atau sinkronisasi cloud. Buat cadangan terenkripsi sebelum mengganti perangkat.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Mengerti'),
                ),
              ],
            ),
          );
        } else if (title == 'Cadangkan data') {
          _backupMenu();
        } else if (title == 'Pengingat') {
          _configureReminder();
        } else if (title == 'Tampilan') {
          showModalBottomSheet<void>(
            context: context,
            builder: (context) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ListTile(title: Text('Tema aplikasi')),
                  ListTile(
                    leading: const Icon(Icons.brightness_auto),
                    title: const Text('Sistem'),
                    onTap: () {
                      unawaited(_updateTheme(ThemeMode.system));
                      Navigator.pop(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.light_mode_outlined),
                    title: const Text('Terang'),
                    onTap: () {
                      unawaited(_updateTheme(ThemeMode.light));
                      Navigator.pop(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.dark_mode_outlined),
                    title: const Text('Gelap'),
                    onTap: () {
                      unawaited(_updateTheme(ThemeMode.dark));
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          );
        } else if (title == 'Mode reproduksi') {
          _pickReproductiveMode();
        } else if (title == 'Muat contoh data') {
          unawaited(_seedDemoData());
        } else if (title == 'Bagikan ringkasan') {
          unawaited(_sharePartnerSummary());
        } else {
          _message(
            '$title memerlukan integrasi perangkat yang belum dikonfigurasi.',
          );
        }
      },
    ),
  );

  Future<void> _seedDemoData() async {
    try {
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      const lengths = [28, 27, 30, 26, 29, 28];
      const levels = [2, 3, 4, 2, 1];
      final span = lengths.reduce((a, b) => a + b) + 8;
      var start = todayStart.subtract(Duration(days: span));
      for (var i = 0; i < lengths.length; i++) {
        const events = <int, Set<String>>{
          0: {'cramps', 'fatigue', 'back_pain'},
          1: {'cramps', 'bloating', 'headache', 'breast_tenderness'},
          2: {'fatigue', 'cravings'},
          3: {'headache', 'acne'},
        };
        for (var d = 0; d < 5; d++) {
          final date = start.add(Duration(days: d));
          await widget.repository.saveDailyLog(
            date: date,
            flowLevel: levels[d],
            symptoms: events[d] ?? <String>{},
            mood: d < 2 ? 2 : 4,
            energy: d < 2 ? 2 : 4,
            sleepHours: 6.5 + (d % 3) * 0.5,
            weightKg: 58.0 + i * 0.3,
            activityMinutes: i.isOdd ? null : 30,
            notes: d == 0 ? 'Hari pertama haid' : null,
            meds: null,
          );
        }
        start = start.add(Duration(days: lengths[i]));
      }
      final flows = await widget.repository.loadFlows();
      if (!mounted) return;
      setState(() {
        _entries
          ..clear()
          ..addAll(
            flows.map(
              (entry) => FlowEntry(
                date: entry.date,
                flow: FlowLevel.values[entry.level.clamp(0, 4)],
              ),
            ),
          );
      });
      await _refreshCycleData();
      if (mounted) _message('Contoh data dimuat. Cek Statistik.');
    } catch (_) {
      if (mounted) _message('Contoh data gagal dimuat. Coba lagi.');
    }
  }

  Future<void> _backupMenu() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(title: Text('Cadangan terenkripsi')),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('Buat cadangan'),
            onTap: () => Navigator.pop(context, 'export'),
          ),
          ListTile(
            leading: const Icon(Icons.file_open_outlined),
            title: const Text('Pulihkan cadangan'),
            onTap: () => Navigator.pop(context, 'import'),
          ),
        ],
      ),
    );
    if (action == 'export') await _exportBackup();
    if (action == 'import') await _importBackup();
  }

  Future<void> _configureReminder() async {
    final service = widget.reminderService;
    if (service == null) {
      _message('Pengingat perangkat belum tersedia.');
      return;
    }
    if (_reminderEnabled) {
      final disable = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Matikan pengingat?'),
          content: const Text('Pengingat lokal harian akan dibatalkan.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Matikan'),
            ),
          ],
        ),
      );
      if (disable != true) return;
      await service.cancel();
      await widget.repository.saveReminderSettings(
        enabled: false,
        time: _reminderTime,
      );
      if (mounted) setState(() => _reminderEnabled = false);
      return;
    }
    final granted = await service.requestPermission();
    if (!mounted) return;
    if (!granted) {
      _message(
        'Izin notifikasi belum diberikan. Aktifkan dari pengaturan perangkat kalau kamu mau.',
      );
      return;
    }
    final parts = (_reminderTime ?? '20:00').split(':').map(int.parse).toList();
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: parts.first, minute: parts.last),
      helpText: 'Pilih waktu pengingat harian',
    );
    if (selected == null) return;
    final time =
        '${selected.hour.toString().padLeft(2, '0')}:${selected.minute.toString().padLeft(2, '0')}';
    try {
      await service.scheduleDaily(selected.hour, selected.minute);
      await widget.repository.saveReminderSettings(enabled: true, time: time);
      if (mounted) {
        setState(() {
          _reminderEnabled = true;
          _reminderTime = time;
        });
      }
      if (mounted) {
        _message(
          'Pengingat lokal diatur. Teksnya tidak memuat detail kesehatan.',
        );
      }
    } catch (_) {
      if (mounted) {
        _message('Pengingat belum berhasil diatur. Coba lagi dari sini.');
      }
    }
  }

  Future<List<String>?> _askPassphrase({required bool confirm}) async {
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => _PassphraseDialog(confirm: confirm),
    );
    if (result == null) return null;
    if (result.first.trim().length < 12 ||
        (confirm && result.first != result.last)) {
      _message(
        confirm && result.first != result.last
            ? 'Kata sandi belum sama.'
            : 'Kata sandi minimal 12 karakter.',
      );
      return null;
    }
    return result;
  }

  Future<void> _sharePartnerSummary() async {
    final prediction = _prediction;
    final summary = buildPartnerSummary(
      lastPeriodLabel: _lastPeriod == null ? null : _dateLabel(_lastPeriod!),
      averageCycleLength: _cycleLength,
      averagePeriodLength: _periodLength,
      nextPeriodLabel: prediction.start == null || prediction.end == null
          ? null
          : '${_dateLabel(prediction.start!)} – ${_dateLabel(prediction.end!)}',
    );
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ringkasan untuk pasangan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(summary, style: const TextStyle(fontSize: 13, height: 1.5)),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: summary));
                      if (!sheetContext.mounted) return;
                      Navigator.pop(sheetContext);
                      _message('Ringkasan disalin.');
                    },
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    label: const Text('Salin'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => unawaited(_savePartnerSummary(summary)),
                    icon: const Icon(Icons.save_alt_outlined, size: 18),
                    label: const Text('.txt'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _savePartnerSummary(String summary) async {
    try {
      final saved = await FilePicker.saveFile(
        dialogTitle: 'Simpan ringkasan untuk pasangan',
        fileName: 'ringkasan-siklus.txt',
        bytes: Uint8List.fromList(utf8.encode(summary)),
      );
      if (saved != null && mounted) _message('Ringkasan disimpan.');
    } catch (_) {
      if (mounted) _message('Ringkasan belum berhasil disimpan. Coba lagi.');
    }
  }

  Future<void> _exportBackup() async {
    final credentials = await _askPassphrase(confirm: true);
    if (credentials == null) return;
    try {
      final data = await widget.repository.exportData();
      final encrypted = await EncryptedBackupService().encrypt(
        data,
        credentials.first,
      );
      final saved = await FilePicker.saveFile(
        dialogTitle: 'Simpan cadangan AIPIK terenkripsi',
        fileName: 'aipik-backup.aipik',
        bytes: Uint8List.fromList(encrypted),
      );
      if (saved != null && mounted) {
        _message('Cadangan terenkripsi berhasil disimpan.');
      }
    } catch (_) {
      if (mounted) _message('Cadangan belum berhasil dibuat. Coba lagi.');
    }
  }

  Future<void> _importBackup() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['aipik'],
      );
      if (file == null) return;
      final fileLength = await file.length();
      if (fileLength != null && fileLength > 10 * 1024 * 1024) {
        _message('Ukuran cadangan maksimal 10 MB.');
        return;
      }
      final credentials = await _askPassphrase(confirm: false);
      if (credentials == null) return;
      final data = await EncryptedBackupService().decrypt(
        await file.readAsBytes(),
        credentials.first,
      );
      final recordCounts = ['profiles', 'cycles', 'flowEntries', 'dailyLogs']
          .map(
            (key) =>
                '${data[key] is List ? (data[key] as List).length : 0} $key',
          )
          .join(' · ');
      if (!mounted) return;
      final action = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Periksa isi cadangan'),
          content: Text(
            '$recordCounts\n\nMerge menyimpan data lokal saat tanggal bentrok. Replace mengganti seluruh data lokal.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, 'merge'),
              child: const Text('Gabungkan'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, 'replace'),
              child: const Text('Ganti semua'),
            ),
          ],
        ),
      );
      if (action == null) return;
      final imported = await widget.repository.importData(
        data,
        replace: action == 'replace',
      );
      await _restoreLocalData();
      if (mounted) _message('$imported catatan berhasil dipulihkan.');
    } catch (_) {
      if (mounted) {
        _message(
          'Cadangan salah, rusak, atau tidak sesuai format. Data lokal tidak berubah.',
        );
      }
    }
  }

  Future<void> _confirmDeleteAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final controller = TextEditingController();
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final canDelete = controller.text.trim().toUpperCase() == 'HAPUS';
            final isDark =
                Theme.of(context).brightness == Brightness.dark;
            return AlertDialog(
              title: const Text('Hapus semua catatan?'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Semua catatan, pengaturan, dan riwayat di perangkat ini akan dihapus permanen. Tindakan ini tidak bisa dibatalkan.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Ketik HAPUS untuk mengonfirmasi',
                      hintText: 'HAPUS',
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: canDelete
                      ? () => Navigator.pop(dialogContext, true)
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: isDark ? _dangerDark : _danger,
                    foregroundColor: isDark ? _ink : Colors.white,
                    disabledBackgroundColor: isDark
                        ? _dangerDark.withValues(alpha: .4)
                        : _danger.withValues(alpha: .4),
                  ),
                  child: const Text('Hapus'),
                ),
              ],
            );
          },
        );
      },
    );
    if (confirmed != true) return;
    try {
      await widget.repository.deleteAll();
    } catch (_) {
      _message('Data belum bisa dihapus. Coba lagi.');
      return;
    }
    var reminderCancelled = true;
    try {
      await widget.reminderService?.cancel();
    } catch (_) {
      reminderCancelled = false;
    }
    widget.onThemeModeChanged?.call(ThemeMode.system);
    setState(() {
      _entries.clear();
      _lastPeriod = null;
      _lastPeriodSkipped = true;
      _onboarded = false;
      _onboardingStep = -1;
      _reminderEnabled = false;
    });
    _message(
      reminderCancelled
          ? 'Semua data dihapus.'
          : 'Data dihapus, tapi pengingat belum berhasil dibatalkan.',
    );
  }

  String _dateLabel(DateTime date) =>
      '${date.day} ${_monthName(date.month)} ${date.year}';

  String _monthName(int month) => const [
    '',
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ][month];
}

class _PassphraseDialog extends StatefulWidget {
  const _PassphraseDialog({required this.confirm});

  final bool confirm;

  @override
  State<_PassphraseDialog> createState() => _PassphraseDialogState();
}

class _PassphraseDialogState extends State<_PassphraseDialog> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.confirm ? 'Kata sandi cadangan' : 'Buka cadangan'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Minimal 12 karakter'),
        ),
        if (widget.confirm)
          TextField(
            controller: _confirmation,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Ulangi kata sandi'),
          ),
        const SizedBox(height: 8),
        const Text(
          'Simpan kata sandi ini di tempat aman. Aplikasi tidak dapat memulihkan cadangan tanpa kata sandi.',
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(
        onPressed: () =>
            Navigator.pop(context, [_password.text, _confirmation.text]),
        child: const Text('Lanjut'),
      ),
    ],
  );
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20, color: _sage),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          text,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
    ],
  );
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 9),
      Text(
        label,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );
}
