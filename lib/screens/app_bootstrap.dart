import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../providers/reminder_provider.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import 'main_shell.dart';

/// Keeps the native splash visible until providers finish loading, then shows home.
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepare());
  }

  Future<void> _prepare() async {
    final tasks = context.read<TaskProvider>();
    final theme = context.read<ThemeProvider>();
    final reminders = context.read<ReminderProvider>();
    await Future.wait([
      tasks.initialization,
      theme.initialization,
      reminders.initialization,
    ]);
    if (!mounted) return;
    FlutterNativeSplash.remove();
    setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) {
      return const MainShell();
    }
    // Match native splash color so there is no flash before removal.
    return const ColoredBox(color: AppColors.darkBgMid);
  }
}
