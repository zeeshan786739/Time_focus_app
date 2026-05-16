import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
    if (state == AppLifecycleState.resumed) {
      context.read<TaskProvider>().syncTimersAfterResume();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final tasks = context.watch<TaskProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: contentMaxWidth(context)),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: screenPadding(context),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      HeaderSection(
                        isDark: theme.isDark,
                        onThemeToggle: () => theme.toggle(),
                      ),
                      const SizedBox(height: 24),
                      _QuoteCard(isDark: theme.isDark),
                      const SizedBox(height: 28),
                      StatsCards(
                        totalHours: tasks.totalFocusHours,
                        completedToday: tasks.tasksCompletedToday,
                        running: tasks.runningTasksCount,
                        streak: tasks.productivityStreak,
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Text(
                            AppStrings.addTask,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const Spacer(),
                          Icon(Icons.add_circle_outline_rounded,
                              color: Theme.of(context).colorScheme.primary),
                        ],
                      ),
                      const SizedBox(height: 12),
                      PrimaryGradientButton(
                        label: 'Create new task',
                        icon: Icons.edit_calendar_rounded,
                        onPressed: () => showAddTaskSheet(context),
                      ),
                      const SizedBox(height: 32),
                      _sectionTitle(context, AppStrings.activeTasks, Icons.play_circle_outline_rounded),
                      const SizedBox(height: 14),
                      if (tasks.activeTasks.isEmpty)
                        _EmptyPanel(
                          icon: Icons.hourglass_empty_rounded,
                          title: AppStrings.noActiveTasks,
                          subtitle: AppStrings.noActiveHint,
                        )
                      else
                        ...tasks.activeTasks.map(
                          (t) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: ActiveTaskCard(task: t),
                          ),
                        ),
                      const SizedBox(height: 28),
                      _sectionTitle(context, AppStrings.completedTasks, Icons.history_rounded),
                      const SizedBox(height: 14),
                      if (tasks.completedTasks.isEmpty)
                        _EmptyPanel(
                          icon: Icons.inbox_rounded,
                          title: AppStrings.noCompleted,
                          subtitle: AppStrings.noCompletedHint,
                        )
                      else
                        ...tasks.completedTasks.map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: CompletedTaskCard(record: r),
                          ),
                        ),
                      const SizedBox(height: 32),
                    ]),
                  ),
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
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.02, end: 0);
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: [
                (isDark ? Colors.white : Colors.black).withValues(alpha: isDark ? 0.07 : 0.04),
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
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
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.05, end: 0);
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
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: isDark ? 0.04 : 0.03),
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
    ).animate().fadeIn(duration: 450.ms);
  }
}
