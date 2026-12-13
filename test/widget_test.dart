import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:drift/native.dart';
import 'package:siklus/data/app_repository.dart';
import 'package:siklus/data/local/app_database.dart';
import 'package:siklus/main.dart';
import 'package:siklus/core/notifications/local_reminder_service.dart';
import 'package:siklus/core/notifications/reminder_notification_client.dart';
import 'package:timezone/timezone.dart' as tz;

class _WidgetReminderClient implements ReminderNotificationClient {
  bool permission = false;
  int? scheduledId;
  int? scheduledHour;
  int? scheduledMinute;
  int? cancelledId;

  @override
  Future<void> initialize({required void Function() onReminderOpened}) async {}

  @override
  Future<bool> requestPermission() async => permission;

  @override
  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required tz.TZDateTime scheduledDate,
  }) async {
    scheduledId = id;
    scheduledHour = hour;
    scheduledMinute = minute;
  }

  @override
  Future<void> cancel(int id) async => cancelledId = id;
}

void main() {
  // Fraunces dipakai via Google Fonts; jangan fetch font di test.
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('first run completes onboarding and opens the Siklus summary', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Siklusmu tersimpan di perangkatmu.'), findsOneWidget);
    await tester.tap(find.text('Mulai tanpa akun'));
    await tester.pumpAndSettle();

    expect(find.text('Tahun lahir (opsional)'), findsOneWidget);
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belum ingat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('Periksa dulu'), findsOneWidget);
    await tester.tap(find.text('Masuk ke Siklus'));
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan'), findsWidgets);
    expect(find.text('Mulai dari catatan haid pertamamu'), findsOneWidget);
    expect(find.text('Catat hari ini'), findsOneWidget);
  });

  testWidgets('quick log saves a flow entry and shows a local confirmation', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp(initiallyOnboarded: true));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Catat hari ini'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Catat hari ini'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sedang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan catatan'));
    await tester.pumpAndSettle();

    expect(find.text('Tersimpan di perangkat'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Sedang'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Sedang'), findsOneWidget);
  });

  testWidgets('quick log undo removes the saved entry and restores state', (
    tester,
  ) async {
    final repository = AppRepository(AppDatabase(NativeDatabase.memory()));
    await tester.pumpWidget(
      MyApp(initiallyOnboarded: true, repository: repository),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Catat hari ini'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Catat hari ini'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sedang'));
    await tester.tap(find.text('Simpan catatan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Urungkan'));
    await tester.pumpAndSettle();

    expect(await repository.loadFlows(), isEmpty);
    expect(find.text('Perubahan dikembalikan'), findsOneWidget);
  });

  testWidgets('full log saves symptom and detailed fields for statistics', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = AppRepository(database);
    await tester.pumpWidget(
      MyApp(initiallyOnboarded: true, repository: repository),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SiklusHome), findsOneWidget);
    expect(find.text('Catat hari ini'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Catatan lengkap'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Catatan lengkap'));
    await tester.pumpAndSettle();

    expect(find.text('Catatan lengkap'), findsNWidgets(2));
    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Kram'));
    await tester.tap(find.widgetWithText(FilterChip, 'Kram'));
    await tester.pump();
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Kram'))
          .selected,
      isTrue,
    );
    await tester.tap(find.text('Simpan catatan'));
    await tester.pumpAndSettle();

    expect(find.text('Tersimpan di perangkat'), findsOneWidget);
    expect(
      (await repository.loadDailyLog(DateTime.now()))?.symptoms,
      contains('cramps'),
    );
    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Gejala yang paling sering dicatat'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Gejala yang paling sering dicatat'), findsOneWidget);
    expect(find.text('Kram'), findsNWidgets(2));
  });

  testWidgets('calendar navigates months and opens selected-date actions', (
    tester,
  ) async {
    final repository = AppRepository(AppDatabase(NativeDatabase.memory()));
    await tester.pumpWidget(
      MyApp(initiallyOnboarded: true, repository: repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final previous = DateTime(now.year, now.month - 1);
    await tester.tap(find.byTooltip('Bulan sebelumnya'));
    await tester.pumpAndSettle();
    expect(
      find.text('${_monthName(previous.month)} ${previous.year}'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Bulan berikutnya'));
    await tester.pumpAndSettle();
    expect(find.text('${_monthName(now.month)} ${now.year}'), findsOneWidget);

    await tester.tap(find.text('1').first);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada catatan'), findsOneWidget);
    expect(find.text('Catat aliran'), findsOneWidget);
    expect(find.text('Buka catatan lengkap'), findsOneWidget);
  });

  testWidgets('calendar distinguishes period history and an ongoing period', (
    tester,
  ) async {
    final repository = AppRepository(AppDatabase(NativeDatabase.memory()));
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    await repository.saveFlow(yesterday, 3);
    await repository.saveFlow(today, 3);

    await tester.pumpWidget(
      MyApp(initiallyOnboarded: true, repository: repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();

    // Label hari dicek lewat traversal aksesibilitas — node-nya juga
    // memuat teks angka hari, jadi cocokkan prefiksnya.
    final labels = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => node.label)
        .toList();
    expect(
      labels.any(
        (label) =>
            label.startsWith(
              '${yesterday.day} ${_monthName(yesterday.month)}, riwayat haid',
            ),
      ),
      isTrue,
      reason: 'labels: $labels',
    );
    expect(
      labels.any(
        (label) =>
            label.startsWith(
              '${today.day} ${_monthName(today.month)}, sedang haid, hari ini',
            ),
      ),
      isTrue,
      reason: 'labels: $labels',
    );

    // Legenda berada di bawah grid — geser dulu sebelum mencarinya.
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat haid'), findsOneWidget);
    expect(find.text('Sedang haid'), findsOneWidget);
    expect(find.text('Perkiraan haid datang'), findsOneWidget);
  });

  testWidgets('future dates show prediction info without logging actions', (
    tester,
  ) async {
    final repository = AppRepository(AppDatabase(NativeDatabase.memory()));
    await tester.pumpWidget(
      MyApp(initiallyOnboarded: true, repository: repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();

    // Tanggal 1 bulan depan selalu tanggal mendatang.
    await tester.tap(find.byTooltip('Bulan berikutnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').first);
    await tester.pumpAndSettle();

    expect(find.text('Catat aliran'), findsNothing);
    expect(find.text('Buka catatan lengkap'), findsNothing);
    expect(
      find.text('Catatan untuk tanggal ini bisa dibuat saat harinya tiba.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'statistics, privacy, reminder fallback, theme and delete flow work',
    (tester) async {
      final repository = AppRepository(AppDatabase(NativeDatabase.memory()));
      await tester.pumpWidget(
        MyApp(initiallyOnboarded: true, repository: repository),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Statistik'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Belum cukup data untuk melihat variasi'),
        findsOneWidget,
      );
      await tester.tap(find.text('6 siklus'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Atur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pusat Privasi'));
      await tester.pumpAndSettle();
      expect(find.textContaining('database terenkripsi'), findsOneWidget);
      await tester.tap(find.text('Mengerti'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengingat'));
      await tester.pumpAndSettle();
      expect(find.text('Pengingat perangkat belum tersedia.'), findsOneWidget);

      await tester.tap(find.text('Tampilan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gelap'));
      await tester.pumpAndSettle();
      expect(await repository.loadThemeMode(), 'dark');
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp).first);
      expect(app.darkTheme?.scaffoldBackgroundColor, const Color(0xFF232333));
      expect(
        app.darkTheme?.colorScheme.onSurfaceVariant,
        const Color(0xFFB7B3C7),
      );
      await tester.tap(find.text('Kalender'));
      await tester.pumpAndSettle();
      expect(app.darkTheme?.colorScheme.surface, const Color(0xFF2F2D42));
      await tester.tap(find.text('Atur'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Hapus semua data'),
        280,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus semua data'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus'), findsOneWidget);
      // Tombol Hapus matang sampai user mengetik HAPUS.
      await tester.enterText(find.byType(TextField), 'HAPUS');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus').last);
      await tester.pumpAndSettle();
      expect(find.text('Mulai tanpa akun'), findsOneWidget);
      expect(await repository.loadProfile(), isNull);
    },
  );

  testWidgets('pregnancy mode swaps hero and hides period predictions', (
    tester,
  ) async {
    final repository = AppRepository(AppDatabase(NativeDatabase.memory()));
    await repository.saveOnboarding(
      birthYear: 2000,
      averageCycleLength: 28,
      averagePeriodLength: 5,
      lastPeriod: DateTime.now().subtract(const Duration(days: 49)),
    );
    await tester.pumpWidget(
      MyApp(initiallyOnboarded: true, repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -320));
    await tester.pumpAndSettle();
    expect(find.text('Perkiraan berikutnya'), findsOneWidget);
    expect(find.text('Haid mulai'), findsOneWidget);

    await tester.tap(find.text('Atur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mode reproduksi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hamil'));
    await tester.pumpAndSettle();
    expect(await repository.loadReproductiveMode(), 'pregnant');
    expect(find.text('Hamil'), findsWidgets);

    await tester.tap(find.text('Ringkasan'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('HAMIL'), findsOneWidget);
    expect(find.textContaining('Minggu ke-7 · Trimester 1'), findsOneWidget);
    expect(find.textContaining('Perkiraan lahir:'), findsOneWidget);
    expect(find.text('Perkiraan berikutnya'), findsNothing);
    expect(find.text('Haid mulai'), findsNothing);
  });

  testWidgets('perimenopause mode keeps predictions and shows info hero', (
    tester,
  ) async {
    final repository = AppRepository(AppDatabase(NativeDatabase.memory()));
    await tester.pumpWidget(
      MyApp(initiallyOnboarded: true, repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Atur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mode reproduksi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perimenopause'));
    await tester.pumpAndSettle();
    expect(await repository.loadReproductiveMode(), 'perimenopause');

    await tester.tap(find.text('Ringkasan'));
    await tester.pumpAndSettle();
    expect(find.text('PERIMENOPAUSE'), findsOneWidget);
    expect(find.text('Catat terus, siklus bisa berubah'), findsOneWidget);
    expect(find.text('Perkiraan berikutnya'), findsOneWidget);
  });

  testWidgets('share summary opens partner sheet', (tester) async {
    final repository = AppRepository(AppDatabase(NativeDatabase.memory()));
    await tester.pumpWidget(
      MyApp(initiallyOnboarded: true, repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Atur'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bagikan ringkasan'));
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan untuk pasangan'), findsOneWidget);
    expect(find.text('Salin'), findsOneWidget);
  });

  testWidgets(
    'reminder permission, schedule and cancel follow settings state',
    (tester) async {
      final repository = AppRepository(AppDatabase(NativeDatabase.memory()));
      final client = _WidgetReminderClient();
      const timezoneChannel = MethodChannel('flutter_timezone');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            timezoneChannel,
            (_) async => 'Asia/Jakarta',
          );
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(timezoneChannel, null),
      );
      final reminderService = LocalReminderService(client: client);
      await reminderService.initialize(onReminderOpened: () {});
      await tester.pumpWidget(
        MyApp(
          initiallyOnboarded: true,
          repository: repository,
          reminderService: reminderService,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Atur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pengingat'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Izin notifikasi belum diberikan'),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 5));
      client.permission = true;
      await tester.tap(find.text('Pengingat'));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Pengingat lokal diatur. Teksnya tidak memuat detail kesehatan.',
        ),
        findsOneWidget,
      );
      expect(client.scheduledId, 73);
      expect(client.scheduledHour, 20);
      expect(client.scheduledMinute, 0);
      expect((await repository.loadReminderSettings()).enabled, isTrue);

      await tester.tap(find.text('Pengingat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Matikan'));
      await tester.pumpAndSettle();
      expect(client.cancelledId, 73);
      expect((await repository.loadReminderSettings()).enabled, isFalse);
    },
  );

  testWidgets('backup export blocks mismatched passphrases', (tester) async {
    await tester.pumpWidget(const MyApp(initiallyOnboarded: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Atur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadangkan data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat cadangan'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.first, 'first-secret-12');
    await tester.enterText(fields.last, 'second-secret-12');
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('Kata sandi belum sama.'), findsOneWidget);
  });
}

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
