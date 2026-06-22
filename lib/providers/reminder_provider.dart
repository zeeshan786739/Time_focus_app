import 'dart:async';

import 'package:flutter/material.dart';

import '../models/reminder_settings_model.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import 'task_provider.dart';

/// Manages daily focus reminder preferences and schedules local notifications.
///
/// Reminders are one-shot schedules for the next eligible time. When the user
/// completes a session today, the pending reminder is cancelled. The schedule
/// is refreshed on app launch, settings changes, and task completion.
class ReminderProvider extends ChangeNotifier {
  ReminderProvider({
    required NotificationService notifications,
    required TaskProvider tasks,
  })  : _notifications = notifications,
        _tasks = tasks {
    _tasks.addListener(_onTasksChanged);
    initialization = _initialize();
  }

  final NotificationService _notifications;
  final TaskProvider _tasks;

  late final Future<void> initialization;
  ReminderSettings _settings = ReminderSettings.defaults;
  Timer? _syncDebounce;

  ReminderSettings get settings => _settings;
  bool get enabled => _settings.enabled;
  TimeOfDay get reminderTime => TimeOfDay(hour: _settings.hour, minute: _settings.minute);

  String get statusLabel {
    if (!_settings.enabled) return 'Daily reminders are off';
    if (_hasCompletedSessionToday()) {
      return 'You already focused today — reminder paused until tomorrow';
    }
    final hour = _settings.hour.toString().padLeft(2, '0');
    final minute = _settings.minute.toString().padLeft(2, '0');
    return 'Next reminder at $hour:$minute';
  }

  Future<void> _initialize() async {
    await _notifications.init();
    _settings = await StorageService.instance.loadReminderSettings();
    await syncReminderSchedule();
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    if (_settings.enabled == value) return;
    _settings = _settings.copyWith(enabled: value);
    notifyListeners();
    unawaited(StorageService.instance.saveReminderSettings(_settings));
    await syncReminderSchedule();
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    _settings = _settings.copyWith(hour: time.hour, minute: time.minute);
    notifyListeners();
    unawaited(StorageService.instance.saveReminderSettings(_settings));
    await syncReminderSchedule();
  }

  Future<void> syncReminderSchedule() async {
    await _notifications.cancelDailyReminder();
    if (!_settings.enabled || _hasCompletedSessionToday()) return;
    await _notifications.scheduleNextDailyReminder(
      hour: _settings.hour,
      minute: _settings.minute,
    );
  }

  bool _hasCompletedSessionToday() {
    final now = DateTime.now();
    return _tasks.completedTasks.any((task) {
      final completed = task.completedAt;
      return completed.year == now.year &&
          completed.month == now.month &&
          completed.day == now.day;
    });
  }

  void _onTasksChanged() {
    _syncDebounce?.cancel();
    _syncDebounce = Timer(const Duration(milliseconds: 450), () {
      unawaited(syncReminderSchedule());
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _syncDebounce?.cancel();
    _tasks.removeListener(_onTasksChanged);
    super.dispose();
  }
}
