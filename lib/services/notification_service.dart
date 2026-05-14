import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../data/app_constants.dart';
import '../models/schedule.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_schedulab_notification',
    );
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  Future<void> scheduleReminder(Schedule schedule) async {
    final start = _parseStartTime(schedule.time);
    if (start == null) {
      return;
    }

    final scheduledTime = nextReminderTime(schedule);

    await _plugin.zonedSchedule(
      schedule.id.hashCode,
      'Jadwal Kuliah Sebentar Lagi',
      '${schedule.courseName} dimulai pukul ${start.label} WIB',
      scheduledTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'schedule_reminders',
          'Pengingat Jadwal',
          channelDescription: 'Pengingat 30 menit sebelum kelas dimulai',
          icon: 'ic_schedulab_notification',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  tz.TZDateTime nextReminderTime(Schedule schedule) {
    final start = _parseStartTime(schedule.time);
    if (start == null) {
      return tz.TZDateTime.now(tz.local);
    }

    final notificationTime = _nextScheduleTime(
      schedule.day,
      start,
    ).subtract(const Duration(minutes: 30));
    return notificationTime.isBefore(tz.TZDateTime.now(tz.local))
        ? notificationTime.add(const Duration(days: 7))
        : notificationTime;
  }

  Future<void> cancelReminder(String id) async {
    await _plugin.cancel(id.hashCode);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  _ScheduleTime? _parseStartTime(String value) {
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(value);
    if (match == null) {
      return null;
    }

    final hour = int.tryParse(match.group(1) ?? '');
    final minute = int.tryParse(match.group(2) ?? '');
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return null;
    }

    return _ScheduleTime(hour, minute);
  }

  tz.TZDateTime _nextScheduleTime(String day, _ScheduleTime time) {
    final now = tz.TZDateTime.now(tz.local);
    final targetWeekday = AppConstants.days.indexOf(day) + 1;
    final weekday = targetWeekday <= 0 ? now.weekday : targetWeekday;
    var date = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    date = date.add(Duration(days: (weekday - date.weekday) % 7));

    if (date.isBefore(now)) {
      date = date.add(const Duration(days: 7));
    }

    return date;
  }
}

class _ScheduleTime {
  const _ScheduleTime(this.hour, this.minute);

  final int hour;
  final int minute;

  String get label =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
