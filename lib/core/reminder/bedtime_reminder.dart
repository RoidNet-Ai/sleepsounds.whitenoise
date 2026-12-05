import 'package:flutter/foundation.dart';
import '../l10n/strings.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Local-only daily bedtime reminder. Nothing leaves the device.
class BedtimeReminder {
  BedtimeReminder._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static const _id = 4101;
  static const _alarmId = 4103;

  /// Called when the wake-up alarm notification is tapped or launches the app.
  static void Function()? onWakeAlarm;

  static Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (r) {
        if (r.payload == 'wake_alarm') onWakeAlarm?.call();
      },
    );
    _ready = true;
  }

  /// Asks for the notification permission (Android 13+). Returns whether
  /// notifications are allowed.
  static Future<bool> requestPermission() async {
    try {
      await _init();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (e) {
      debugPrint('reminder permission failed: $e');
      return false;
    }
  }

  /// Schedules (or replaces) the daily reminder at [minutesAfterMidnight].
  static Future<void> schedule(
    int minutesAfterMidnight, {
    required String title,
    required String body,
    required Strings s,
  }) async {
    try {
      await _init();
      final now = tz.TZDateTime.now(tz.local);
      var at = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        minutesAfterMidnight ~/ 60,
        minutesAfterMidnight % 60,
      );
      if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        id: _id,
        title: title,
        body: body,
        scheduledDate: at,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'bedtime_reminder',
            s.notifChannelBedtime,
            channelDescription: s.notifChannelBedtimeDesc,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('reminder schedule failed: $e');
    }
  }

  /// One-off notification [after] from now (used for the trial-end reminder).
  static Future<void> scheduleOnce(
    Duration after, {
    required String title,
    required String body,
    required Strings s,
  }) async {
    try {
      await _init();
      final at = tz.TZDateTime.now(tz.local).add(after);
      await _plugin.zonedSchedule(
        id: 4102,
        title: title,
        body: body,
        scheduledDate: at,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'trial_reminder',
            s.notifChannelTrial,
            channelDescription: s.notifChannelTrialDesc,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('one-off reminder failed: $e');
    }
  }

  static Future<void> cancel() async {
    try {
      await _init();
      await _plugin.cancel(id: _id);
    } catch (e) {
      debugPrint('reminder cancel failed: $e');
    }
  }

  /// True when the app was started by the wake-up alarm notification.
  static Future<bool> launchedByAlarm() async {
    try {
      await _init();
      final d = await _plugin.getNotificationAppLaunchDetails();
      return (d?.didNotificationLaunchApp ?? false) &&
          d?.notificationResponse?.payload == 'wake_alarm';
    } catch (_) {
      return false;
    }
  }

  /// Daily wake-up alarm at [minutesAfterMidnight]. Opens the app, which
  /// starts the wake mix with a slow fade-in. Uses an inexact alarm (no exact-alarm
  /// or full-screen permissions), so it may fire a few minutes late.
  static Future<void> scheduleAlarm(
    int minutesAfterMidnight, {
    required String title,
    required String body,
    required Strings s,
  }) async {
    try {
      await _init();
      final now = tz.TZDateTime.now(tz.local);
      var at = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        minutesAfterMidnight ~/ 60,
        minutesAfterMidnight % 60,
      );
      if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        id: _alarmId,
        title: title,
        body: body,
        scheduledDate: at,
        payload: 'wake_alarm',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'wake_alarm',
            s.notifChannelWake,
            channelDescription: s.notifChannelWakeDesc,
            importance: Importance.max,
            priority: Priority.high,
            category: AndroidNotificationCategory.alarm,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('alarm schedule failed: $e');
    }
  }

  static Future<void> cancelAlarm() async {
    try {
      await _init();
      await _plugin.cancel(id: _alarmId);
    } catch (e) {
      debugPrint('alarm cancel failed: $e');
    }
  }
}
