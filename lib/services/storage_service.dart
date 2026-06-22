import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/reminder_settings_model.dart';
import '../models/task_model.dart';

const _keyTasks = 'focus_time_tasks_v1';
const _keyDark = 'focus_time_dark_v1';
const _keyReminder = 'focusflow_reminder_v1';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  Timer? _tasksDebounce;
  List<TaskModel>? _pendingActive;
  List<CompletedTaskRecord>? _pendingCompleted;
  bool _flushInFlight = false;

  Future<void> saveTasks({
    required List<TaskModel> active,
    required List<CompletedTaskRecord> completed,
    bool immediate = false,
  }) async {
    _pendingActive = List<TaskModel>.from(active);
    _pendingCompleted = List<CompletedTaskRecord>.from(completed);
    _tasksDebounce?.cancel();
    if (immediate) {
      await _flushTasks();
      return;
    }
    _tasksDebounce = Timer(const Duration(milliseconds: 450), () {
      unawaited(_flushTasks());
    });
  }

  Future<void> flushTasks() async {
    _tasksDebounce?.cancel();
    await _flushTasks();
  }

  Future<void> _flushTasks() async {
    if (_pendingActive == null || _pendingCompleted == null) return;
    if (_flushInFlight) return;
    _flushInFlight = true;
    final active = _pendingActive!;
    final completed = _pendingCompleted!;
    try {
      final prefs = await SharedPreferences.getInstance();
      final map = {
        'active': active.map((e) => e.toJson()).toList(),
        'completed': completed.map((e) => e.toJson()).toList(),
      };
      await prefs.setString(_keyTasks, jsonEncode(map));
    } finally {
      _flushInFlight = false;
    }
  }

  Future<({List<TaskModel> active, List<CompletedTaskRecord> completed})> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyTasks);
    if (raw == null || raw.isEmpty) {
      return (active: <TaskModel>[], completed: <CompletedTaskRecord>[]);
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final active = (map['active'] as List<dynamic>)
          .map((e) => TaskModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final completed = (map['completed'] as List<dynamic>)
          .map((e) => CompletedTaskRecord.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return (active: active, completed: completed);
    } catch (_) {
      return (active: <TaskModel>[], completed: <CompletedTaskRecord>[]);
    }
  }

  Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDark, isDark);
  }

  Future<bool> loadDarkMode({bool defaultDark = true}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDark) ?? defaultDark;
  }

  Future<void> saveReminderSettings(ReminderSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyReminder, jsonEncode(settings.toJson()));
  }

  Future<ReminderSettings> loadReminderSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyReminder);
    if (raw == null || raw.isEmpty) return ReminderSettings.defaults;
    try {
      return ReminderSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return ReminderSettings.defaults;
    }
  }

  void dispose() {
    _tasksDebounce?.cancel();
  }
}
