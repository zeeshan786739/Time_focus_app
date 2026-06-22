import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/constants/app_strings.dart';

class NotificationService {
  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  final Set<int> _shownNotificationIds = <int>{};

  Future<void> init() async {
    if (kIsWeb) return;
    if (_initialized) return;

    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(android: android, iOS: darwin, macOS: darwin);

      await _plugin.initialize(settings);

      if (Platform.isAndroid) {
        const channel = AndroidNotificationChannel(
          'focus_complete',
          'Focus sessions',
          description: 'Alerts when a focus timer completes',
          importance: Importance.high,
        );
        await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(channel);
        await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      } else if (Platform.isIOS || Platform.isMacOS) {
        await _plugin
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }

      _initialized = true;
    } catch (_) {
      // Notifications are optional; the app should keep working without them.
    }
  }

  Future<void> showFocusComplete({required String taskTitle}) async {
    if (kIsWeb || !_initialized) return;

    final notificationId = taskTitle.hashCode & 0x7fffffff;
    if (_shownNotificationIds.contains(notificationId)) return;
    _shownNotificationIds.add(notificationId);

    const android = AndroidNotificationDetails(
      'focus_complete',
      'Focus sessions',
      channelDescription: 'Alerts when a focus timer completes',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );
    const darwin = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(android: android, iOS: darwin, macOS: darwin);

    try {
      await _plugin.show(
        notificationId,
        AppStrings.appName,
        'Session complete: $taskTitle',
        details,
      );
    } catch (_) {
      _shownNotificationIds.remove(notificationId);
    }
  }
}
