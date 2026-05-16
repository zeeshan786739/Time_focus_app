import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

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
        value: totalHours < 0.05 ? '${(totalHours * 60).round()}m total' : '${totalHours.toStringAsFixed(1)}h total',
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
            Expanded(child: _StatCard(data: items[i], index: i)),
          ],
        ],
      );
    }

    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 14),
        itemBuilder: (context, i) => SizedBox(
          width: 156,
          child: _StatCard(data: items[i], index: i),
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
  const _StatCard({required this.data, required this.index});

  final _StatData data;
  final int index;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                (isDark ? Colors.white : Colors.black).withValues(alpha: isDark ? 0.08 : 0.04),
                data.accent.withValues(alpha: isDark ? 0.08 : 0.06),
              ],
            ),
            border: Border.all(
              color: isDark ? AppColors.strokeDark : AppColors.strokeLight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                blurRadius: 20,
                offset: const Offset(0, 10),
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
                    Text(
                      data.title,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                          ),
                    ),
                  ],
                ),
                const Spacer(),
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
                const SizedBox(height: 10),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: data.progress),
                  duration: Duration(milliseconds: 900 + index * 120),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: v,
                        minHeight: 5,
                        backgroundColor:
                            (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
                        color: data.accent,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (80 * index).ms, duration: 450.ms)
        .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic);
  }
}
