import 'package:flutter/foundation.dart';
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
    );
    _ready = true;
  }

  /// Asks for the notification permission (Android 13+). Returns whether
  /// notifications are allowed.
  static Future<bool> requestPermission() async {
    try {
      await _init();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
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
  }) async {
    try {
      await _init();
      final now = tz.TZDateTime.now(tz.local);
      var at = tz.TZDateTime(tz.local, now.year, now.month, now.day,
          minutesAfterMidnight ~/ 60, minutesAfterMidnight % 60);
      if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        id: _id,
        title: title,
        body: body,
        scheduledDate: at,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'bedtime_reminder',
            'Bedtime reminder',
            channelDescription: 'Daily reminder to wind down with sleep sounds',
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
  }) async {
    try {
      await _init();
      final at = tz.TZDateTime.now(tz.local).add(after);
      await _plugin.zonedSchedule(
        id: 4102,
        title: title,
        body: body,
        scheduledDate: at,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'trial_reminder',
            'Trial reminder',
            channelDescription: 'Reminder before a free trial ends',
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
}
