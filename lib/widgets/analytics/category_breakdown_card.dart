import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/analytics_model.dart';
import '../../models/task_model.dart';

class CategoryBreakdownCard extends StatelessWidget {
  const CategoryBreakdownCard({super.key, required this.categories});

  final List<CategoryFocusStats> categories;

  static Color _colorFor(TaskCategory category) {
    return switch (category) {
      TaskCategory.work => AppColors.accent,
      TaskCategory.study => const Color(0xFF38BDF8),
      TaskCategory.health => AppColors.secondaryAccent,
      TaskCategory.personal => AppColors.warning,
      TaskCategory.deepWork => const Color(0xFFF43F5E),
    };
  }

  @override
  Widget build(BuildContext context) {
    final ranked = List<CategoryFocusStats>.from(categories)
      ..sort((a, b) => b.focusSeconds.compareTo(a.focusSeconds));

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
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Category breakdown',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 16),
              for (final item in ranked) ...[
                _CategoryRow(
                  label: item.category.label,
                  sessions: item.sessionCount,
                  duration: formatFocusDuration(item.focusSeconds),
                  percentage: item.percentage,
                  color: _colorFor(item.category),
                ),
                if (item != ranked.last) const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.label,
    required this.sessions,
    required this.duration,
    required this.percentage,
    required this.color,
  });

  final String label;
  final int sessions;
  final String duration;
  final double percentage;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Text(
              duration,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$sessions sessions · ${(percentage * 100).round()}%',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percentage.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: color.withValues(alpha: 0.12),
            color: color,
          ),
        ),
      ],
    );
  }
}
