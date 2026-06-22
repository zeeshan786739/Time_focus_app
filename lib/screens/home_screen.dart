import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/responsive.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/active_task_card.dart';
import '../widgets/add_task_modal.dart';
import '../widgets/completed_task_card.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/header_section.dart';
import '../widgets/stats_cards.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final tasks = context.read<TaskProvider>();
    if (state == AppLifecycleState.resumed) {
      tasks.syncTimersAfterResume();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      unawaited(tasks.flushPersistence());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: contentMaxWidth(context)),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              cacheExtent: 480,
              slivers: [
                SliverPadding(
                  padding: screenPadding(context),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const _HeaderBar(),
                      const SizedBox(height: 24),
                      const _QuoteCard(),
                      const SizedBox(height: 28),
                      const _StatsSection(),
                      const SizedBox(height: 28),
                      _AddTaskSection(onPressed: () => showAddTaskSheet(context)),
                      const SizedBox(height: 32),
                      _sectionTitle(context, AppStrings.activeTasks, Icons.play_circle_outline_rounded),
                      const SizedBox(height: 14),
                    ]),
                  ),
                ),
                const _ActiveTasksSliver(),
                SliverPadding(
                  padding: screenPadding(context),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 28),
                      _sectionTitle(context, AppStrings.completedTasks, Icons.history_rounded),
                      const SizedBox(height: 14),
                    ]),
                  ),
                ),
                const _CompletedTasksSliver(),
                SliverPadding(
                  padding: screenPadding(context),
                  sliver: const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar();

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<ThemeProvider, bool>((p) => p.isDark);
    return HeaderSection(
      isDark: isDark,
      onThemeToggle: () => context.read<ThemeProvider>().toggle(),
    );
  }
}

class _StatsSection extends StatelessWidget {
  const _StatsSection();

  @override
  Widget build(BuildContext context) {
    final stats = context.select<TaskProvider, (double, int, int, int)>(
      (p) => (p.totalFocusHours, p.tasksCompletedToday, p.runningTasksCount, p.productivityStreak),
    );
    return StatsCards(
      totalHours: stats.$1,
      completedToday: stats.$2,
      running: stats.$3,
      streak: stats.$4,
    );
  }
}

class _AddTaskSection extends StatelessWidget {
  const _AddTaskSection({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              AppStrings.addTask,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const Spacer(),
            Icon(Icons.add_circle_outline_rounded, color: Theme.of(context).colorScheme.primary),
          ],
        ),
        const SizedBox(height: 12),
        PrimaryGradientButton(
          label: 'Create new task',
          icon: Icons.edit_calendar_rounded,
          onPressed: onPressed,
        ),
      ],
    );
  }
}

class _ActiveTasksSliver extends StatelessWidget {
  const _ActiveTasksSliver();

  @override
  Widget build(BuildContext context) {
    context.select<TaskProvider, int>((p) => p.structureVersion);
    final taskIds = context.read<TaskProvider>().activeTaskIds;
    final horizontalPadding = screenPadding(context).left;

    if (taskIds.isEmpty) {
      return SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        sliver: const SliverToBoxAdapter(
          child: _EmptyPanel(
            icon: Icons.hourglass_empty_rounded,
            title: AppStrings.noActiveTasks,
            subtitle: AppStrings.noActiveHint,
          ),
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      sliver: SliverList.separated(
        itemCount: taskIds.length,
        separatorBuilder: (context, index) => const SizedBox(height: 14),
        itemBuilder: (context, index) => ActiveTaskCard(taskId: taskIds[index]),
      ),
    );
  }
}

class _CompletedTasksSliver extends StatelessWidget {
  const _CompletedTasksSliver();

  @override
  Widget build(BuildContext context) {
    context.select<TaskProvider, int>((p) => p.structureVersion);
    final completed = context.read<TaskProvider>().completedTasks;
    final horizontalPadding = screenPadding(context).left;

    if (completed.isEmpty) {
      return SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        sliver: const SliverToBoxAdapter(
          child: _EmptyPanel(
            icon: Icons.inbox_rounded,
            title: AppStrings.noCompleted,
            subtitle: AppStrings.noCompletedHint,
          ),
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      sliver: SliverList.separated(
        itemCount: completed.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) => CompletedTaskCard(record: completed[index]),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              (isDark ? const Color(0xFF1E293B) : Colors.white).withValues(alpha: isDark ? 0.75 : 0.9),
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            ],
          ),
          border: Border.all(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.format_quote_rounded,
                size: 36,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.65),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  AppStrings.quote,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.5,
                        fontStyle: FontStyle.italic,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.85),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
        ),
        color: (isDark ? const Color(0xFF1E293B) : Colors.white).withValues(alpha: isDark ? 0.45 : 0.65),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 44,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
          ),
        ],
      ),
    );
  }
}
