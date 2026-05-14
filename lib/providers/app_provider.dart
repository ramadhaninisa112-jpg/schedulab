import 'package:flutter/material.dart';

import '../data/app_constants.dart';
import '../models/notification_record.dart';
import '../models/profile.dart';
import '../models/schedule.dart';
import '../services/json_storage_service.dart';
import '../services/notification_service.dart';

class AppProvider extends ChangeNotifier {
  final JsonStorageService _storage = JsonStorageService();

  List<Schedule> _schedules = [];
  List<NotificationRecord> _notifications = [];
  StudentProfile _profile = const StudentProfile();
  bool _notificationsEnabled = true;
  String _themeKey = 'softBlue';
  bool _isLoading = true;

  List<Schedule> get schedules => List.unmodifiable(_schedules);
  List<NotificationRecord> get notifications =>
      List.unmodifiable(_notifications);
  StudentProfile get profile => _profile;
  bool get notificationsEnabled => _notificationsEnabled;
  String get themeKey => _themeKey;
  bool get isLoading => _isLoading;

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    final scheduleJson = await _storage.readList('schedules.json');
    final notificationJson = await _storage.readList('notifications.json');
    final profileJson = await _storage.readMap('profile.json');
    final themeJson = await _storage.readMap('theme.json');

    _schedules = scheduleJson
        .whereType<Map<String, dynamic>>()
        .map(Schedule.fromJson)
        .toList();
    _notifications = notificationJson
        .whereType<Map<String, dynamic>>()
        .map(NotificationRecord.fromJson)
        .toList();
    _profile = StudentProfile.fromJson(profileJson);
    _notificationsEnabled = themeJson['notificationsEnabled'] as bool? ?? true;
    _themeKey = themeJson['themeKey'] as String? ?? 'softBlue';
    if (!AppConstants.themeOptions.containsKey(_themeKey)) {
      _themeKey = 'softBlue';
    }

    _sortSchedules();
    _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _isLoading = false;
    notifyListeners();
  }

  List<Schedule> schedulesForDay(String day) {
    return _schedules.where((schedule) => schedule.day == day).toList();
  }

  List<Schedule> todaysSchedules() {
    final weekday = DateTime.now().weekday;
    if (weekday < DateTime.monday || weekday > DateTime.sunday) {
      return [];
    }
    return schedulesForDay(AppConstants.days[weekday - 1]);
  }

  List<Schedule> searchSchedules(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return schedules;
    }

    return _schedules.where((schedule) {
      return schedule.courseName.toLowerCase().contains(normalized) ||
          schedule.day.toLowerCase().contains(normalized) ||
          schedule.lecturer.toLowerCase().contains(normalized) ||
          schedule.room.toLowerCase().contains(normalized) ||
          schedule.time.toLowerCase().contains(normalized);
    }).toList();
  }

  Future<void> saveSchedule(Schedule schedule) async {
    final index = _schedules.indexWhere((item) => item.id == schedule.id);
    if (index >= 0) {
      _schedules[index] = schedule;
    } else {
      _schedules.add(schedule);
    }

    _sortSchedules();
    await _saveSchedules();
    if (_notificationsEnabled) {
      try {
        await NotificationService.instance.cancelReminder(schedule.id);
        await NotificationService.instance.scheduleReminder(schedule);
      } catch (_) {
        // Reminder permission/device issues must not block local JSON updates.
      }
      await addNotificationHistory(
        title: 'Jadwal Kuliah Sebentar Lagi',
        body:
            '${schedule.courseName} dimulai pukul ${_startLabel(schedule.time)} WIB (${schedule.day})',
        createdAt: NotificationService.instance
            .nextReminderTime(schedule)
            .toLocal(),
      );
    }
    notifyListeners();
  }

  Future<void> deleteSchedule(String id) async {
    _schedules.removeWhere((schedule) => schedule.id == id);
    await _saveSchedules();
    try {
      await NotificationService.instance.cancelReminder(id);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> clearSchedules() async {
    _schedules = [];
    await _saveSchedules();
    try {
      await NotificationService.instance.cancelAll();
    } catch (_) {}
    notifyListeners();
  }

  Future<void> saveProfile(StudentProfile profile) async {
    _profile = profile;
    await _storage.writeMap('profile.json', profile.toJson());
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _saveSettings();
    if (value) {
      for (final schedule in _schedules) {
        try {
          await NotificationService.instance.scheduleReminder(schedule);
        } catch (_) {}
      }
    } else {
      try {
        await NotificationService.instance.cancelAll();
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> setTheme(String key) async {
    if (!AppConstants.themeOptions.containsKey(key)) {
      return;
    }

    _themeKey = key;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> addNotificationHistory({
    required String title,
    required String body,
    DateTime? createdAt,
  }) async {
    _notifications.insert(
      0,
      NotificationRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        body: body,
        createdAt: createdAt ?? DateTime.now(),
      ),
    );
    await _storage.writeList(
      'notifications.json',
      _notifications.map((item) => item.toJson()).toList(),
    );
    notifyListeners();
  }

  Future<void> clearNotificationHistory() async {
    _notifications = [];
    await _storage.writeList('notifications.json', []);
    notifyListeners();
  }

  Future<void> _saveSchedules() async {
    await _storage.writeList(
      'schedules.json',
      _schedules.map((schedule) => schedule.toJson()).toList(),
    );
  }

  Future<void> _saveSettings() async {
    await _storage.writeMap('theme.json', {
      'themeKey': _themeKey,
      'notificationsEnabled': _notificationsEnabled,
    });
  }

  void _sortSchedules() {
    _schedules.sort((a, b) {
      final dayCompare = AppConstants.days
          .indexOf(a.day)
          .compareTo(AppConstants.days.indexOf(b.day));
      if (dayCompare != 0) {
        return dayCompare;
      }
      return a.time.compareTo(b.time);
    });
  }

  String _startLabel(String value) {
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(value);
    if (match == null) {
      return value;
    }
    return '${match.group(1)!.padLeft(2, '0')}:${match.group(2)!}';
  }
}
