import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/core/notifications/local_reminder_service.dart';
import 'package:siklus/core/notifications/reminder_notification_client.dart';
import 'package:timezone/timezone.dart' as tz;

class _FakeReminderClient implements ReminderNotificationClient {
  void Function()? onOpened;
  bool permission = false;
  int? scheduledId;
  int? scheduledHour;
  int? scheduledMinute;
  tz.TZDateTime? scheduledDate;
  int? cancelledId;

  @override
  Future<void> initialize({required void Function() onReminderOpened}) async {
    onOpened = onReminderOpened;
  }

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
    this.scheduledDate = scheduledDate;
  }

  @override
  Future<void> cancel(int id) async => cancelledId = id;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const timezoneChannel = MethodChannel('flutter_timezone');
  late _FakeReminderClient client;
  late LocalReminderService service;

  setUp(() {
    client = _FakeReminderClient();
    service = LocalReminderService(client: client);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(timezoneChannel, (_) async => 'Asia/Jakarta');
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(timezoneChannel, null);
  });

  test('initializes local timezone and notification open callback', () async {
    var opened = false;
    await service.initialize(onReminderOpened: () => opened = true);

    expect(tz.local.name, 'Asia/Jakarta');
    client.onOpened!.call();
    expect(opened, isTrue);
  });

  test(
    'forwards permission result and schedules a private daily reminder',
    () async {
      client.permission = true;
      expect(await service.requestPermission(), isTrue);

      await service.scheduleDaily(23, 59);

      expect(client.scheduledId, 73);
      expect(client.scheduledHour, 23);
      expect(client.scheduledMinute, 59);
      expect(client.scheduledDate!.hour, 23);
      expect(client.scheduledDate!.minute, 59);
      expect(
        client.scheduledDate!.isAfter(tz.TZDateTime.now(tz.local)),
        isTrue,
      );
    },
  );

  test('cancels the configured reminder id', () async {
    await service.cancel();

    expect(client.cancelledId, 73);
  });
}
