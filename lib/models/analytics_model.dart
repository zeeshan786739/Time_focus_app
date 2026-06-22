import 'task_model.dart';

class TodayFocusStats {
  const TodayFocusStats({
    required this.focusSeconds,
    required this.completedSessions,
    required this.activeSessions,
    required this.productivityScore,
  });

  final int focusSeconds;
  final int completedSessions;
  final int activeSessions;
  final int productivityScore;
}

class DayFocusStats {
  const DayFocusStats({
    required this.label,
    required this.focusSeconds,
    required this.sessionCount,
    required this.isToday,
  });

  final String label;
  final int focusSeconds;
  final int sessionCount;
  final bool isToday;
}

class WeeklyFocusStats {
  const WeeklyFocusStats({
    required this.days,
    required this.totalFocusSeconds,
    required this.bestDayLabel,
  });

  final List<DayFocusStats> days;
  final int totalFocusSeconds;
  final String bestDayLabel;
}

class CategoryFocusStats {
  const CategoryFocusStats({
    required this.category,
    required this.focusSeconds,
    required this.sessionCount,
    required this.percentage,
  });

  final TaskCategory category;
  final int focusSeconds;
  final int sessionCount;
  final double percentage;
}

class StreakStats {
  const StreakStats({
    required this.currentStreak,
    required this.bestStreak,
  });

  final int currentStreak;
  final int bestStreak;
}

class FocusAnalyticsSnapshot {
  const FocusAnalyticsSnapshot({
    required this.today,
    required this.weekly,
    required this.categories,
    required this.streak,
  });

  final TodayFocusStats today;
  final WeeklyFocusStats weekly;
  final List<CategoryFocusStats> categories;
  final StreakStats streak;
}
