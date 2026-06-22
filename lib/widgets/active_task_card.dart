import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/formatters.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import 'custom_buttons.dart';

class ActiveTaskCard extends StatelessWidget {
  const ActiveTaskCard({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final listenable = context.read<TaskProvider>().listenableFor(taskId);
    return _ActiveTaskCardFrame(
      listenable: listenable,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TaskTimerRing(listenable: listenable),
                const SizedBox(width: 16),
                Expanded(child: _TaskDetailsSection(listenable: listenable)),
              ],
            ),
            const SizedBox(height: 16),
            _TaskActionBar(taskId: taskId, listenable: listenable),
          ],
        ),
      ),
    );
  }
}

class _ActiveTaskCardFrame extends StatefulWidget {
  const _ActiveTaskCardFrame({
    required this.listenable,
    required this.child,
  });

  final ValueListenable<TaskModel> listenable;
  final Widget child;

  @override
  State<_ActiveTaskCardFrame> createState() => _ActiveTaskCardFrameState();
}

class _ActiveTaskCardFrameState extends State<_ActiveTaskCardFrame> {
  bool _pending = false;
  Widget? _framedChild;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TaskModel>(
      valueListenable: widget.listenable,
      builder: (context, task, child) {
        if (_framedChild == null || task.completionPending != _pending) {
          _pending = task.completionPending;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          _framedChild = DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (isDark ? const Color(0xFF1E293B) : Colors.white)
                      .withValues(alpha: isDark ? 0.78 : 0.92),
                  _pending
                      ? AppColors.secondaryAccent.withValues(alpha: isDark ? 0.14 : 0.1)
                      : AppColors.accent.withValues(alpha: isDark ? 0.08 : 0.05),
                ],
              ),
              border: Border.all(
                color: _pending
                    ? AppColors.secondaryAccent.withValues(alpha: 0.55)
                    : (isDark ? AppColors.strokeDark : AppColors.strokeLight),
                width: _pending ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: _pending
                      ? AppColors.secondaryAccent.withValues(alpha: 0.14)
                      : Colors.black.withValues(alpha: isDark ? 0.16 : 0.04),
                  blurRadius: _pending ? 16 : 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: child,
          );
        }
        return _framedChild!;
      },
      child: widget.child,
    );
  }
}

class _TaskTimerRing extends StatelessWidget {
  const _TaskTimerRing({required this.listenable});

  final ValueListenable<TaskModel> listenable;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ValueListenableBuilder<TaskModel>(
        valueListenable: listenable,
        builder: (context, task, _) {
          final pending = task.completionPending;
          return SizedBox(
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
          );
        },
      ),
    );
  }
}

class _TaskDetailsSection extends StatefulWidget {
  const _TaskDetailsSection({required this.listenable});

  final ValueListenable<TaskModel> listenable;

  @override
  State<_TaskDetailsSection> createState() => _TaskDetailsSectionState();
}

class _TaskDetailsSectionState extends State<_TaskDetailsSection> {
  TaskModel? _cachedTask;
  Widget? _cachedChild;

  bool _sameMeta(TaskModel a, TaskModel b) {
    return a.title == b.title &&
        a.description == b.description &&
        a.priority == b.priority &&
        a.category == b.category &&
        a.isRunning == b.isRunning &&
        a.completionPending == b.completionPending;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TaskModel>(
      valueListenable: widget.listenable,
      builder: (context, task, _) {
        if (_cachedTask != null && _sameMeta(_cachedTask!, task) && _cachedChild != null) {
          return _cachedChild!;
        }
        _cachedTask = task;
        _cachedChild = _TaskDetailsBody(task: task);
        return _cachedChild!;
      },
    );
  }
}

class _TaskDetailsBody extends StatelessWidget {
  const _TaskDetailsBody({required this.task});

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
    final pending = task.completionPending;
    return Column(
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
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _Badge(label: task.priority.label, color: _priorityColor()),
            _Badge(
              label: task.category.label,
              color: AppColors.accent.withValues(alpha: 0.85),
            ),
            if (task.isRunning && !pending)
              const _Badge(label: 'Running', color: AppColors.secondaryAccent),
            if (pending) const _Badge(label: 'Complete', color: AppColors.secondaryAccent),
          ],
        ),
      ],
    );
  }
}

class _TaskActionBar extends StatefulWidget {
  const _TaskActionBar({required this.taskId, required this.listenable});

  final String taskId;
  final ValueListenable<TaskModel> listenable;

  @override
  State<_TaskActionBar> createState() => _TaskActionBarState();
}

class _TaskActionBarState extends State<_TaskActionBar> {
  bool? _isRunning;
  bool? _pending;
  Widget? _cachedBar;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TaskProvider>();
    return ValueListenableBuilder<TaskModel>(
      valueListenable: widget.listenable,
      builder: (context, task, _) {
        if (_cachedBar != null &&
            _isRunning == task.isRunning &&
            _pending == task.completionPending) {
          return _cachedBar!;
        }
        _isRunning = task.isRunning;
        _pending = task.completionPending;
        _cachedBar = Row(
          children: [
            GlassIconButton(
              icon: task.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
              onPressed: task.completionPending ? null : () => provider.togglePlayPause(widget.taskId),
              tooltip: task.isRunning ? 'Pause' : 'Play',
              iconColor: task.completionPending ? null : AppColors.accent,
            ),
            const SizedBox(width: 8),
            GlassIconButton(
              icon: Icons.restart_alt_rounded,
              onPressed: task.completionPending ? null : () => provider.resetTask(widget.taskId),
              tooltip: 'Reset',
            ),
            const SizedBox(width: 8),
            GlassIconButton(
              icon: Icons.delete_outline_rounded,
              onPressed: () => provider.deleteTask(widget.taskId),
              tooltip: 'Delete',
              iconColor: AppColors.danger,
            ),
            const Spacer(),
            FilledButton.tonalIcon(
              onPressed: task.completionPending
                  ? () => provider.markSessionDone(widget.taskId)
                  : () => provider.completeTaskManually(widget.taskId),
              icon: const Icon(Icons.task_alt_rounded, size: 18),
              label: Text(task.completionPending ? 'Mark done' : 'Complete'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        );
        return _cachedBar!;
      },
    );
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
