import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/formatters.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import 'custom_buttons.dart';

class ActiveTaskCard extends StatelessWidget {
  const ActiveTaskCard({super.key, required this.task});

  final TaskModel task;

  Color _priorityColor() {
    return switch (task.priority) {
      TaskPriority.low => AppColors.secondaryAccent,
      TaskPriority.medium => AppColors.warning,
      TaskPriority.high => AppColors.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final p = context.read<TaskProvider>();
    final pending = task.completionPending;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                (isDark ? Colors.white : Colors.black).withValues(alpha: isDark ? 0.07 : 0.03),
                pending
                    ? AppColors.secondaryAccent.withValues(alpha: isDark ? 0.12 : 0.08)
                    : AppColors.accent.withValues(alpha: isDark ? 0.06 : 0.04),
              ],
            ),
            border: Border.all(
              color: pending
                  ? AppColors.secondaryAccent.withValues(alpha: 0.55)
                  : (isDark ? AppColors.strokeDark : AppColors.strokeLight),
              width: pending ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: pending
                    ? AppColors.secondaryAccent.withValues(alpha: 0.2)
                    : Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: pending ? 28 : 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 76,
                      height: 76,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: task.durationSeconds == 0 ? 0 : task.progress,
                            strokeWidth: 5,
                            backgroundColor:
                                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
                            color: pending ? AppColors.secondaryAccent : AppColors.accent,
                          ),
                          Center(
                            child: Text(
                              formatCountdown(task.remainingSeconds),
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          if (task.description != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              task.description!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.55),
                                  ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _Badge(
                                label: task.priority.label,
                                color: _priorityColor(),
                              ),
                              _Badge(
                                label: task.category.label,
                                color: AppColors.accent.withValues(alpha: 0.85),
                              ),
                              if (task.isRunning && !pending)
                                const _Badge(
                                  label: 'Running',
                                  color: AppColors.secondaryAccent,
                                ),
                              if (pending)
                                const _Badge(
                                  label: 'Complete',
                                  color: AppColors.secondaryAccent,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    GlassIconButton(
                      icon: task.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      onPressed: pending ? null : () => p.togglePlayPause(task.id),
                      tooltip: task.isRunning ? 'Pause' : 'Play',
                      iconColor: pending ? null : AppColors.accent,
                    ),
                    const SizedBox(width: 8),
                    GlassIconButton(
                      icon: Icons.restart_alt_rounded,
                      onPressed: pending ? null : () => p.resetTask(task.id),
                      tooltip: 'Reset',
                    ),
                    const SizedBox(width: 8),
                    GlassIconButton(
                      icon: Icons.delete_outline_rounded,
                      onPressed: () => p.deleteTask(task.id),
                      tooltip: 'Delete',
                      iconColor: AppColors.danger,
                    ),
                    const Spacer(),
                    FilledButton.tonalIcon(
                      onPressed: pending
                          ? () => p.markSessionDone(task.id)
                          : () => p.completeTaskManually(task.id),
                      icon: const Icon(Icons.task_alt_rounded, size: 18),
                      label: Text(pending ? 'Mark done' : 'Complete'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate(key: ValueKey(task.id))
        .fadeIn(duration: 400.ms, curve: Curves.easeOut)
        .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic);
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
