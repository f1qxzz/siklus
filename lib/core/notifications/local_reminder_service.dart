import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:siklus/core/notifications/reminder_notification_client.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class LocalReminderService {
  LocalReminderService({ReminderNotificationClient? client})
    : _client = client ?? PluginReminderNotificationClient();

  static const reminderId = 73;
  final ReminderNotificationClient _client;

  Future<void> initialize({required void Function() onReminderOpened}) async {
    tz_data.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    await _client.initialize(onReminderOpened: onReminderOpened);
  }

  Future<bool> requestPermission() => _client.requestPermission();

  Future<void> scheduleDaily(int hour, int minute) async {
    final now = tz.TZDateTime.now(tz.local);
    var first = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!first.isAfter(now)) first = first.add(const Duration(days: 1));
    await _client.scheduleDaily(
      id: reminderId,
      hour: hour,
      minute: minute,
      scheduledDate: first,
    );
  }

  Future<void> cancel() => _client.cancel(reminderId);
}

class PluginReminderNotificationClient implements ReminderNotificationClient {
  PluginReminderNotificationClient({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  @override
  Future<void> initialize({required void Function() onReminderOpened}) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (_) => onReminderOpened(),
    );
  }

  @override
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: false,
            sound: false,
          ) ??
          false;
    }
    return false;
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required tz.TZDateTime scheduledDate,
  }) => _plugin.zonedSchedule(
    id: id,
    title: 'AIPIK',
    body: 'Waktunya cek-in dengan dirimu. Catat jika kamu mau.',
    scheduledDate: scheduledDate,
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        'aipik_daily_reminder',
        'Pengingat harian',
        channelDescription: 'Pengingat generik tanpa informasi kesehatan.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        visibility: NotificationVisibility.private,
      ),
      iOS: DarwinNotificationDetails(presentSound: false),
    ),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    payload: 'today-log',
    matchDateTimeComponents: DateTimeComponents.time,
  );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);
}
