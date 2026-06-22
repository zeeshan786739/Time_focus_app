import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'providers/analytics_provider.dart';
import 'providers/reminder_provider.dart';
import 'providers/task_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/app_bootstrap.dart';
import 'services/audio_service.dart';
import 'services/notification_service.dart';
import 'widgets/animated_background.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  final notifications = NotificationService();
  runApp(
    FocusFlowApp(
      navigatorKey: rootNavigatorKey,
      notifications: notifications,
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(notifications.init());
  });
}

class FocusFlowApp extends StatelessWidget {
  const FocusFlowApp({
    super.key,
    required this.navigatorKey,
    required this.notifications,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final NotificationService notifications;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => AudioService(), dispose: (_, a) => a.dispose()),
        Provider<NotificationService>.value(value: notifications),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (c) => TaskProvider(
            navigatorKey: navigatorKey,
            audioService: c.read<AudioService>(),
            notificationService: c.read<NotificationService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (c) => AnalyticsProvider(c.read<TaskProvider>()),
        ),
        ChangeNotifierProvider(
          create: (c) => ReminderProvider(
            notifications: c.read<NotificationService>(),
            tasks: c.read<TaskProvider>(),
          ),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return AnimatedBackground(
            isDark: theme.isDark,
            child: MaterialApp(
              navigatorKey: navigatorKey,
              debugShowCheckedModeBanner: false,
              title: AppStrings.appName,
              theme: buildAppTheme(isDark: false),
              darkTheme: buildAppTheme(isDark: true),
              themeMode: theme.themeMode,
              themeAnimationDuration: const Duration(milliseconds: 220),
              themeAnimationCurve: Curves.easeOutCubic,
              home: const AppBootstrap(),
            ),
          );
        },
      ),
    );
  }
}
