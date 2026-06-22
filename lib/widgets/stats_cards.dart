import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/responsive.dart';

class StatsCards extends StatelessWidget {
  const StatsCards({
    super.key,
    required this.totalHours,
    required this.completedToday,
    required this.running,
    required this.streak,
  });

  final double totalHours;
  final int completedToday;
  final int running;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final wide = isWideLayout(context);
    final items = [
      _StatData(
        title: 'Focus hours',
        value: totalHours < 0.05
            ? '${(totalHours * 60).round()}m total'
            : '${totalHours.toStringAsFixed(1)}h total',
        icon: Icons.timer_outlined,
        accent: AppColors.accent,
        progress: (totalHours / 24).clamp(0.0, 1.0),
      ),
      _StatData(
        title: 'Done today',
        value: '$completedToday',
        subtitle: 'sessions',
        icon: Icons.check_circle_outline_rounded,
        accent: AppColors.secondaryAccent,
        progress: (completedToday / 8).clamp(0.0, 1.0),
      ),
      _StatData(
        title: 'In flow',
        value: '$running',
        subtitle: 'running',
        icon: Icons.bolt_rounded,
        accent: AppColors.warning,
        progress: running == 0 ? 0.0 : 0.65,
      ),
      _StatData(
        title: 'Streak',
        value: '$streak',
        subtitle: 'day streak',
        icon: Icons.local_fire_department_rounded,
        accent: const Color(0xFFF43F5E),
        progress: (streak / 14).clamp(0.0, 1.0),
      ),
    ];

    if (wide) {
      return Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 14),
            Expanded(child: _StatCard(data: items[i])),
          ],
        ],
      );
    }

    return SizedBox(
      height: 144,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        cacheExtent: 320,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 14),
        itemBuilder: (context, i) => SizedBox(
          width: 156,
          child: _StatCard(data: items[i]),
        ),
      ),
    );
  }
}

class _StatData {
  const _StatData({
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
    required this.progress,
    this.subtitle,
  });

  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color accent;
  final double progress;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data});

  final _StatData data;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              (isDark ? const Color(0xFF1E293B) : Colors.white).withValues(alpha: isDark ? 0.82 : 0.94),
              data.accent.withValues(alpha: isDark ? 0.1 : 0.07),
            ],
          ),
          border: Border.all(
            color: isDark ? AppColors.strokeDark : AppColors.strokeLight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.05),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: data.accent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(data.icon, size: 20, color: data.accent),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      data.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                data.value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
              ),
              if (data.subtitle != null)
                Text(
                  data.subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
                      ),
                ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: data.progress,
                  minHeight: 5,
                  backgroundColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
                  color: data.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
