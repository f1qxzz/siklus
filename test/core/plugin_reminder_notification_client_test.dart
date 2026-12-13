import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/core/notifications/local_reminder_service.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class _AndroidNotifications extends AndroidFlutterLocalNotificationsPlugin {
  bool? permission = true;
  DidReceiveNotificationResponseCallback? response;
  int? notificationId;
  String? title;
  String? body;
  String? payload;
  AndroidNotificationDetails? details;
  AndroidScheduleMode? mode;
  DateTimeComponents? recurrence;
  int? cancelledId;

  @override
  Future<bool> initialize({
    required AndroidInitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async {
    response = onDidReceiveNotificationResponse;
    return true;
  }

  @override
  Future<bool?> requestNotificationsPermission() async => permission;

  @override
  Future<void> zonedSchedule({
    required int id,
    String? title,
    String? body,
    required tz.TZDateTime scheduledDate,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
    AndroidNotificationDetails? notificationDetails,
    AndroidScheduleMode scheduleMode = AndroidScheduleMode.exact,
  }) async {
    notificationId = id;
    this.title = title;
    this.body = body;
    this.payload = payload;
    details = notificationDetails;
    mode = scheduleMode;
    recurrence = matchDateTimeComponents;
  }

  @override
  Future<void> cancel({required int id, String? tag}) async => cancelledId = id;
}

class _IosNotifications extends IOSFlutterLocalNotificationsPlugin {
  bool? permission = true;
  bool? alert;
  bool? badge;
  bool? sound;

  @override
  Future<bool> initialize({
    required DarwinInitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async => true;

  @override
  Future<bool?> requestPermissions({
    bool sound = false,
    bool alert = false,
    bool badge = false,
    bool provisional = false,
    bool critical = false,
    bool carPlay = false,
    bool providesAppNotificationSettings = false,
  }) async {
    this.alert = alert;
    this.badge = badge;
    this.sound = sound;
    return permission;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TargetPlatform? previousTarget;

  setUp(() {
    FlutterLocalNotificationsPlatform.instance = _AndroidNotifications();
    previousTarget = debugDefaultTargetPlatformOverride;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = previousTarget;
    FlutterLocalNotificationsPlatform.instance = _AndroidNotifications();
  });

  test(
    'Android plugin adapter sets generic private daily notification',
    () async {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('UTC'));
      final native = _AndroidNotifications();
      FlutterLocalNotificationsPlatform.instance = native;
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final client = PluginReminderNotificationClient();
      var opened = false;
      await client.initialize(onReminderOpened: () => opened = true);
      native.response!(
        const NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
        ),
      );
      expect(opened, isTrue);
      expect(await client.requestPermission(), isTrue);

      final scheduled = tz.TZDateTime.now(tz.local)
          .add(const Duration(hours: 1));
      await client.scheduleDaily(
        id: 73,
        hour: scheduled.hour,
        minute: scheduled.minute,
        scheduledDate: scheduled,
      );
      expect(native.notificationId, 73);
      expect(native.title, 'AIPIK');
      expect(native.body, isNot(contains('haid')));
      expect(native.payload, 'today-log');
      expect(native.details!.visibility, NotificationVisibility.private);
      expect(native.mode, AndroidScheduleMode.inexactAllowWhileIdle);
      expect(native.recurrence, DateTimeComponents.time);
      await client.cancel(73);
      expect(native.cancelledId, 73);
    },
  );

  test('iOS permission request asks only for private alert delivery', () async {
    final native = _IosNotifications();
    FlutterLocalNotificationsPlatform.instance = native;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    expect(
      await PluginReminderNotificationClient().requestPermission(),
      isTrue,
    );
    expect(native.alert, isTrue);
    expect(native.badge, isFalse);
    expect(native.sound, isFalse);
  });
}
