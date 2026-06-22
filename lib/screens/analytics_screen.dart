import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/formatters.dart';
import '../core/utils/responsive.dart';
import '../models/analytics_model.dart';
import '../providers/analytics_provider.dart';
import '../widgets/analytics/analytics_summary_card.dart';
import '../widgets/analytics/category_breakdown_card.dart';
import '../widgets/analytics/streak_card.dart';
import '../widgets/analytics/weekly_focus_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataVersion = context.select<AnalyticsProvider, int>((provider) => provider.dataVersion);
    final snapshot = context.read<AnalyticsProvider>().snapshot;

    return KeyedSubtree(
      key: ValueKey<int>(dataVersion),
      child: Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: contentMaxWidth(context)),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                SliverPadding(
                  padding: screenPadding(context),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Text(
                        AppStrings.analyticsTitle,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Insights from your completed focus sessions.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                            ),
                      ),
                      const SizedBox(height: 24),
                      StreakCard(streak: snapshot.streak),
                      const SizedBox(height: 20),
                      _TodayGrid(snapshot: snapshot),
                      const SizedBox(height: 20),
                      WeeklyFocusChart(weekly: snapshot.weekly),
                      const SizedBox(height: 20),
                      CategoryBreakdownCard(categories: snapshot.categories),
                      const SizedBox(height: 24),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}

class _TodayGrid extends StatelessWidget {
  const _TodayGrid({required this.snapshot});

  final FocusAnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final today = snapshot.today;
    final cards = [
      AnalyticsSummaryCard(
        title: 'Focus time',
        value: formatFocusDurationLong(today.focusSeconds),
        subtitle: 'Total focused today',
        icon: Icons.timer_outlined,
        accent: AppColors.accent,
      ),
      AnalyticsSummaryCard(
        title: 'Completed',
        value: '${today.completedSessions}',
        subtitle: 'Sessions finished today',
        icon: Icons.check_circle_outline_rounded,
        accent: AppColors.secondaryAccent,
      ),
      AnalyticsSummaryCard(
        title: 'Active',
        value: '${today.activeSessions}',
        subtitle: 'Tasks in your queue',
        icon: Icons.bolt_rounded,
        accent: AppColors.warning,
      ),
      AnalyticsSummaryCard(
        title: 'Score',
        value: '${today.productivityScore}',
        subtitle: 'Productivity score',
        icon: Icons.auto_graph_rounded,
        accent: const Color(0xFFF43F5E),
      ),
    ];

    final wide = isWideLayout(context);
    if (wide) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 14),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: cards[2]),
              const SizedBox(width: 14),
              Expanded(child: cards[3]),
            ],
          ),
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 12),
            Expanded(child: cards[1]),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: cards[2]),
            const SizedBox(width: 12),
            Expanded(child: cards[3]),
          ],
        ),
      ],
    );
  }
}
