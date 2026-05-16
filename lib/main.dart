import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/task_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'services/audio_service.dart';
import 'services/notification_service.dart';
import 'widgets/animated_background.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final notifications = NotificationService();
  await notifications.init();
  runApp(
    FocusTimeApp(
      navigatorKey: rootNavigatorKey,
      notifications: notifications,
    ),
  );
}

class FocusTimeApp extends StatelessWidget {
  const FocusTimeApp({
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
          )..init(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return AnimatedBackground(
            isDark: theme.isDark,
            child: MaterialApp(
              navigatorKey: navigatorKey,
              debugShowCheckedModeBanner: false,
              title: 'Focus Time',
              theme: buildAppTheme(isDark: false),
              darkTheme: buildAppTheme(isDark: true),
              themeMode: theme.themeMode,
              themeAnimationDuration: const Duration(milliseconds: 420),
              themeAnimationCurve: Curves.easeInOutCubic,
              home: const SplashScreen(),
            ),
          );
        },
      ),
    );
  }
}
