import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../core/constants/app_strings.dart';
import 'custom_buttons.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({
    super.key,
    required this.isDark,
    required this.onThemeToggle,
  });

  final bool isDark;
  final VoidCallback onThemeToggle;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEEE, MMM d').format(DateTime.now());
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.appName,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
              ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.04, end: 0),
              const SizedBox(height: 8),
              Text(
                _greeting(),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                    ),
              ).animate().fadeIn(delay: 80.ms, duration: 450.ms).slideY(begin: 0.06, end: 0),
              const SizedBox(height: 6),
              Text(
                dateStr,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
              ).animate().fadeIn(delay: 140.ms, duration: 400.ms),
            ],
          ),
        ),
        GlassIconButton(
          icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          onPressed: onThemeToggle,
          tooltip: isDark ? 'Light mode' : 'Dark mode',
        ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.85, 0.85)),
      ],
    );
  }
}
