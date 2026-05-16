import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_strings.dart';
import '../models/task_model.dart';
import '../services/audio_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../widgets/focus_completion_dialog.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider({
    required GlobalKey<NavigatorState> navigatorKey,
    required AudioService audioService,
    required NotificationService notificationService,
  })  : _navigatorKey = navigatorKey,
        _audio = audioService,
        _notifications = notificationService;

  final GlobalKey<NavigatorState> _navigatorKey;
  final AudioService _audio;
  final NotificationService _notifications;

  final List<TaskModel> _active = [];
  final List<CompletedTaskRecord> _completed = [];
  Timer? _ticker;

  final List<TaskModel> _completionQueue = [];
  bool _dialogOpen = false;

  List<TaskModel> get activeTasks => List.unmodifiable(_active);
  List<CompletedTaskRecord> get completedTasks => List.unmodifiable(_completed);

  double get totalFocusHours =>
      _completed.fold<double>(0, (sum, t) => sum + t.durationSeconds / 3600.0);

  int get tasksCompletedToday {
    final now = DateTime.now();
    return _completed.where((t) {
      final d = t.completedAt;
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }).length;
  }

  int get runningTasksCount => _active
      .where((t) => t.isRunning && !t.completionPending && t.remainingSeconds > 0)
      .length;

  int get productivityStreak => _computeStreak();

  int _computeStreak() {
    if (_completed.isEmpty) return 0;
    final days = <DateTime>{};
    for (final t in _completed) {
      days.add(DateTime(t.completedAt.year, t.completedAt.month, t.completedAt.day));
    }
    final now = DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    if (!days.contains(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (days.contains(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Future<void> init() async {
    final data = await StorageService.instance.loadTasks();
    _active
      ..clear()
      ..addAll(data.active);
    _completed
      ..clear()
      ..addAll(data.completed);
    syncTimersAfterResume();
    if (_active.any((t) => t.isRunning && !t.completionPending && t.remainingSeconds > 0)) {
      _ensureTicker();
    }
    notifyListeners();
  }

  void syncTimersAfterResume() {
    final now = DateTime.now();
    var changed = false;
    final done = <TaskModel>[];
    for (var i = 0; i < _active.length; i++) {
      final t = _active[i];
      if (!t.isRunning || t.completionPending || t.remainingSeconds <= 0) continue;
      if (t.lastTickAt == null) {
        _active[i] = t.copyWith(lastTickAt: now);
        changed = true;
        continue;
      }
      final elapsed = now.difference(t.lastTickAt!).inSeconds;
      if (elapsed <= 0) continue;
      changed = true;
      final nextRem = max(0, t.remainingSeconds - elapsed);
      if (nextRem <= 0) {
        _active[i] = t.copyWith(
          remainingSeconds: 0,
          isRunning: false,
          completionPending: true,
          clearLastTick: true,
        );
        done.add(_active[i]);
      } else {
        _active[i] = t.copyWith(remainingSeconds: nextRem, lastTickAt: now);
      }
    }
    if (changed) {
      notifyListeners();
      unawaited(_persist());
    }
    for (final t in done) {
      _beginCompletionFlow(t);
    }
  }

  void _tick() {
    final now = DateTime.now();
    var changed = false;
    final completions = <TaskModel>[];
    for (var i = 0; i < _active.length; i++) {
      final t = _active[i];
      if (t.completionPending || !t.isRunning || t.remainingSeconds <= 0) continue;
      changed = true;
      final nextRem = t.remainingSeconds - 1;
      if (nextRem <= 0) {
        _active[i] = t.copyWith(
          remainingSeconds: 0,
          isRunning: false,
          completionPending: true,
          clearLastTick: true,
        );
        completions.add(_active[i]);
      } else {
        _active[i] = t.copyWith(remainingSeconds: nextRem, lastTickAt: now);
      }
    }
    if (changed) {
      notifyListeners();
      unawaited(_persist());
    }
    for (final c in completions) {
      _beginCompletionFlow(c);
    }
  }

  void _ensureTicker() {
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _stopTickerIfIdle() {
    final needs = _active.any(
      (t) => t.isRunning && !t.completionPending && t.remainingSeconds > 0,
    );
    if (!needs) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  Future<void> _persist() => StorageService.instance.saveTasks(
        active: _active,
        completed: _completed,
      );

  void _hapticAlarm() {
    for (var i = 0; i < 4; i++) {
      Future<void>.delayed(Duration(milliseconds: 120 * i), () {
        HapticFeedback.heavyImpact();
      });
    }
  }

  void _beginCompletionFlow(TaskModel task) {
    if (!task.completionPending) return;
    if (_completionQueue.any((t) => t.id == task.id)) return;
    _completionQueue.add(task);
    unawaited(_notifications.showFocusComplete(taskTitle: task.title));
    unawaited(_audio.startAlarmLoop());
    _hapticAlarm();
    unawaited(_tryShowCompletionDialog());
  }

  Future<void> _tryShowCompletionDialog() async {
    if (_dialogOpen || _completionQueue.isEmpty) return;
    _dialogOpen = true;
    final task = _completionQueue.first;
    final ctx = _navigatorKey.currentContext;
    if (ctx == null) {
      _dialogOpen = false;
      return;
    }
    await showDialog<void>(
      context: ctx,
      barrierDismissible: false,
      builder: (c) => FocusCompletionDialog(
        title: AppStrings.focusCompletedTitle,
        onStopAlarm: () {
          unawaited(_audio.stopAlarm());
        },
        onMarkDone: () {
          unawaited(_audio.stopAlarm());
          markSessionDone(task.id, closeDialogIfOpen: false);
          Navigator.of(c).pop();
        },
      ),
    );
    _completionQueue.removeWhere((t) => t.id == task.id);
    _dialogOpen = false;
    if (_completionQueue.isNotEmpty) {
      unawaited(_tryShowCompletionDialog());
    }
  }

  Future<void> addTask({
    required String title,
    String? description,
    required int durationSeconds,
    required TaskPriority priority,
    required TaskCategory category,
  }) async {
    final task = TaskModel(
      id: const Uuid().v4(),
      title: title.trim(),
      description: description?.trim().isEmpty == true ? null : description?.trim(),
      durationSeconds: durationSeconds,
      remainingSeconds: durationSeconds,
      priority: priority,
      category: category,
      isRunning: false,
      createdAt: DateTime.now(),
    );
    _active.insert(0, task);
    notifyListeners();
    await _persist();
  }

  Future<void> deleteTask(String id) async {
    final wasPending = _active.any((t) => t.id == id && t.completionPending);
    if (wasPending) {
      unawaited(_audio.stopAlarm());
    }
    _active.removeWhere((t) => t.id == id);
    _completionQueue.removeWhere((t) => t.id == id);
    _stopTickerIfIdle();
    notifyListeners();
    await _persist();
  }

  Future<void> togglePlayPause(String id) async {
    final i = _active.indexWhere((t) => t.id == id);
    if (i < 0) return;
    final t = _active[i];
    if (t.completionPending) return;
    if (t.isRunning) {
      _active[i] = t.copyWith(isRunning: false, clearLastTick: true);
      _stopTickerIfIdle();
    } else {
      if (t.remainingSeconds <= 0) return;
      _active[i] = t.copyWith(isRunning: true, lastTickAt: DateTime.now());
      _ensureTicker();
    }
    notifyListeners();
    await _persist();
  }

  Future<void> resetTask(String id) async {
    final i = _active.indexWhere((t) => t.id == id);
    if (i < 0) return;
    final t = _active[i];
    _active[i] = t.copyWith(
      remainingSeconds: t.durationSeconds,
      isRunning: false,
      completionPending: false,
      clearLastTick: true,
    );
    _stopTickerIfIdle();
    notifyListeners();
    await _persist();
  }

  Future<void> completeTaskManually(String id) async {
    final i = _active.indexWhere((t) => t.id == id);
    if (i < 0) return;
    final t = _active[i];
    unawaited(_audio.stopAlarm());
    final record = CompletedTaskRecord(
      id: t.id,
      title: t.title,
      description: t.description,
      durationSeconds: t.durationSeconds,
      priority: t.priority,
      category: t.category,
      completedAt: DateTime.now(),
    );
    _completed.insert(0, record);
    _active.removeAt(i);
    _completionQueue.removeWhere((x) => x.id == id);
    _stopTickerIfIdle();
    notifyListeners();
    await _persist();
  }

  Future<void> markSessionDone(String id, {bool closeDialogIfOpen = true}) async {
    final i = _active.indexWhere((t) => t.id == id && t.completionPending);
    if (i < 0) return;
    unawaited(_audio.stopAlarm());
    final t = _active[i];
    final record = CompletedTaskRecord(
      id: t.id,
      title: t.title,
      description: t.description,
      durationSeconds: t.durationSeconds,
      priority: t.priority,
      category: t.category,
      completedAt: DateTime.now(),
    );
    _completed.insert(0, record);
    _active.removeAt(i);
    _completionQueue.removeWhere((x) => x.id == id);
    if (closeDialogIfOpen && _dialogOpen) {
      final ctx = _navigatorKey.currentContext;
      if (ctx != null && Navigator.of(ctx).canPop()) {
        Navigator.of(ctx).pop();
      }
    }
    _stopTickerIfIdle();
    notifyListeners();
    await _persist();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
