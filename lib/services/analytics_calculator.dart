import 'package:intl/intl.dart';

import '../models/analytics_model.dart';
import '../models/task_model.dart';

abstract final class AnalyticsCalculator {
  static FocusAnalyticsSnapshot compute({
    required List<CompletedTaskRecord> completed,
    required int activeSessionCount,
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final todayStart = DateTime(clock.year, clock.month, clock.day);
    final todayCompleted = completed.where((t) => !_isBeforeDay(t.completedAt, todayStart)).toList();
    final todaySeconds = todayCompleted.fold<int>(0, (sum, t) => sum + t.durationSeconds);
    final streak = _computeStreakStats(completed, clock);

    return FocusAnalyticsSnapshot(
      today: TodayFocusStats(
        focusSeconds: todaySeconds,
        completedSessions: todayCompleted.length,
        activeSessions: activeSessionCount,
        productivityScore: _productivityScore(
          focusSecondsToday: todaySeconds,
          sessionsToday: todayCompleted.length,
          streak: streak.currentStreak,
        ),
      ),
      weekly: _weeklyStats(completed, clock),
      categories: _categoryBreakdown(completed),
      streak: streak,
    );
  }

  static bool _isBeforeDay(DateTime value, DateTime dayStart) {
    final d = DateTime(value.year, value.month, value.day);
    return d.isBefore(dayStart);
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static int _productivityScore({
    required int focusSecondsToday,
    required int sessionsToday,
    required int streak,
  }) {
    final minutes = focusSecondsToday / 60;
    final sessionScore = (sessionsToday * 20).clamp(0, 60);
    final timeScore = (minutes / 5).floor().clamp(0, 30);
    final streakBonus = (streak * 2).clamp(0, 10);
    return (sessionScore + timeScore + streakBonus).clamp(0, 100);
  }

  static WeeklyFocusStats _weeklyStats(List<CompletedTaskRecord> completed, DateTime now) {
    final monday = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    final days = <DayFocusStats>[];
    var total = 0;
    var bestSeconds = 0;
    var bestLabel = '—';

    for (var i = 0; i < 7; i++) {
      final day = monday.add(Duration(days: i));
      final sessions = completed.where((t) => _isSameDay(t.completedAt, day)).toList();
      final seconds = sessions.fold<int>(0, (sum, t) => sum + t.durationSeconds);
      total += seconds;
      if (seconds > bestSeconds) {
        bestSeconds = seconds;
        bestLabel = DateFormat('EEE').format(day);
      }
      days.add(
        DayFocusStats(
          label: DateFormat('E').format(day),
          focusSeconds: seconds,
          sessionCount: sessions.length,
          isToday: _isSameDay(day, now),
        ),
      );
    }

    return WeeklyFocusStats(
      days: days,
      totalFocusSeconds: total,
      bestDayLabel: bestSeconds > 0 ? bestLabel : '—',
    );
  }

  static List<CategoryFocusStats> _categoryBreakdown(List<CompletedTaskRecord> completed) {
    final totals = <TaskCategory, ({int seconds, int count})>{};
    for (final category in TaskCategory.values) {
      totals[category] = (seconds: 0, count: 0);
    }
    for (final task in completed) {
      final current = totals[task.category]!;
      totals[task.category] = (
        seconds: current.seconds + task.durationSeconds,
        count: current.count + 1,
      );
    }

    final grandTotal = totals.values.fold<int>(0, (sum, e) => sum + e.seconds);
    return TaskCategory.values.map((category) {
      final data = totals[category]!;
      final pct = grandTotal == 0 ? 0.0 : data.seconds / grandTotal;
      return CategoryFocusStats(
        category: category,
        focusSeconds: data.seconds,
        sessionCount: data.count,
        percentage: pct,
      );
    }).toList();
  }

  static StreakStats _computeStreakStats(List<CompletedTaskRecord> completed, DateTime now) {
    if (completed.isEmpty) {
      return const StreakStats(currentStreak: 0, bestStreak: 0);
    }

    final days = <DateTime>{};
    for (final task in completed) {
      days.add(DateTime(task.completedAt.year, task.completedAt.month, task.completedAt.day));
    }

    final sortedDays = days.toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in sortedDays) {
      if (previous != null && day.difference(previous).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) best = run;
      previous = day;
    }

    var current = 0;
    var cursor = DateTime(now.year, now.month, now.day);
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (days.contains(cursor)) {
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return StreakStats(currentStreak: current, bestStreak: best);
  }
}
