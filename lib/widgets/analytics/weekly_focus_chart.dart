import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/analytics_model.dart';

class WeeklyFocusChart extends StatelessWidget {
  const WeeklyFocusChart({super.key, required this.weekly});

  final WeeklyFocusStats weekly;

  @override
  Widget build(BuildContext context) {
    final maxSeconds = weekly.days.fold<int>(
      0,
      (max, day) => day.focusSeconds > max ? day.focusSeconds : max,
    );
    final maxBar = maxSeconds == 0 ? 1 : maxSeconds;

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.45),
          border: Border.all(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'This week',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const Spacer(),
                  Text(
                    formatFocusDurationLong(weekly.totalFocusSeconds),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Best day: ${weekly.bestDayLabel}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 132,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final day in weekly.days) ...[
                      Expanded(
                        child: _DayBar(
                          day: day,
                          maxSeconds: maxBar,
                        ),
                      ),
                      if (day != weekly.days.last) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.maxSeconds});

  final DayFocusStats day;
  final int maxSeconds;

  @override
  Widget build(BuildContext context) {
    final ratio = day.focusSeconds / maxSeconds;
    final barHeight = 88.0 * ratio.clamp(0.0, 1.0);
    final color = day.isToday ? AppColors.accent : AppColors.accent.withValues(alpha: 0.55);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (day.sessionCount > 0)
          Text(
            '${day.sessionCount}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
                  fontSize: 10,
                ),
          ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          height: barHeight < 6 && day.focusSeconds > 0 ? 6 : barHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                color,
                color.withValues(alpha: 0.55),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          day.label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w500,
                color: day.isToday
                    ? AppColors.accent
                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
              ),
        ),
      ],
    );
  }
}
