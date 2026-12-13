import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    _configureLocalTimezone();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    try {
      await _plugin.initialize(settings: initSettings);
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
    _initialized = true;
  }

  void _configureLocalTimezone() {
    try {
      final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
      if (offsetMs == const Duration(hours: 5, minutes: 30).inMilliseconds) {
        tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
        return;
      }
      for (final loc in tz.timeZoneDatabase.locations.values) {
        if (loc.currentTimeZone.offset.inMilliseconds == offsetMs) {
          tz.setLocalLocation(loc);
          return;
        }
      }
    } catch (e) {
      debugPrint('Timezone config fallback to UTC: $e');
    }
  }

  Future<bool> requestPermissions() async {
    await initialize();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final notifGranted = await android.requestNotificationsPermission() ?? true;
        final canExact = await android.canScheduleExactNotifications() ?? false;
        if (!canExact) {
          await android.requestExactAlarmsPermission();
        }
        return notifGranted;
      }
    } catch (e) {
      debugPrint('Notification permission check failed: $e');
    }
    return true;
  }

  Future<void> sendTestNotification() async {
    await initialize();
    await requestPermissions();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_attendance_reminder',
        'Daily Attendance Reminder',
        channelDescription:
            'Reminds you to mark today\'s lectures in AttendRA',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.show(
      id: 9999,
      title: 'AttendRA Notifications Active!',
      body: 'Your daily attendance reminders and low-attendance alerts are working.',
      notificationDetails: details,
    );
  }

  Future<void> scheduleDailyReminder({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    await initialize();
    const reminderId = 1001;
    try {
      await _plugin.cancel(id: reminderId);
      if (!enabled) return;

      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_attendance_reminder_v2',
          'Daily Attendance Reminder',
          channelDescription:
              'Reminds you to mark today\'s lectures in AttendRA',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final canExact = await android?.canScheduleExactNotifications() ?? false;

      await _plugin.zonedSchedule(
        id: reminderId,
        title: 'Mark Today\'s Attendance',
        body:
            'Open AttendRA to update today\'s lectures and keep your stats accurate.',
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: canExact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('Failed to schedule daily reminder: $e');
    }
  }

  Future<void> showLowAttendanceAlert({
    required String subjectName,
    required double percentage,
    required double minTarget,
  }) async {
    await initialize();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'low_attendance_alert',
        'Low Attendance Alerts',
        channelDescription: 'Alerts when a subject drops below target attendance',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    try {
      await _plugin.show(
        id: subjectName.hashCode & 0x7FFFFFFF,
        title: 'Attendance Alert: $subjectName',
        body:
            'Current attendance is ${percentage.toStringAsFixed(1)}% (below ${minTarget.toStringAsFixed(0)}%).',
        notificationDetails: details,
      );
    } catch (e) {
      debugPrint('Failed to show low attendance alert: $e');
    }
  }

  Future<void> cancelAll() async {
    await initialize();
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
