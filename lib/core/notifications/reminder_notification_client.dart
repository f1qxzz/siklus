import 'package:timezone/timezone.dart' as tz;

abstract interface class ReminderNotificationClient {
  Future<void> initialize({required void Function() onReminderOpened});

  Future<bool> requestPermission();

  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required tz.TZDateTime scheduledDate,
  });

  Future<void> cancel(int id);
}
