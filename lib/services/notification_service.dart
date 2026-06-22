import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/constants/app_strings.dart';

const _focusCompleteChannelId = 'focus_complete';
const _dailyReminderChannelId = 'focus_daily_reminder';
const _dailyReminderNotificationId = 9001;

class NotificationService {
  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _timeZonesReady = false;
  final Set<int> _shownNotificationIds = <int>{};

  Future<void> init() async {
    if (kIsWeb) return;
    if (_initialized) return;

    try {
      _ensureTimeZones();
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(android: android, iOS: darwin, macOS: darwin);

      await _plugin.initialize(settings);
      await _ensureChannels();

      if (Platform.isAndroid) {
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

  void _ensureTimeZones() {
    if (_timeZonesReady) return;
    tz_data.initializeTimeZones();
    _timeZonesReady = true;
  }

  Future<void> _ensureChannels() async {
    if (!Platform.isAndroid) return;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;

    const completeChannel = AndroidNotificationChannel(
      _focusCompleteChannelId,
      'Focus sessions',
      description: 'Alerts when a focus timer completes',
      importance: Importance.high,
    );
    const reminderChannel = AndroidNotificationChannel(
      _dailyReminderChannelId,
      'Daily focus reminders',
      description: 'Encourages a daily focus session',
      importance: Importance.defaultImportance,
    );
    await android.createNotificationChannel(completeChannel);
    await android.createNotificationChannel(reminderChannel);
  }

  Future<void> showFocusComplete({required String taskTitle}) async {
    if (kIsWeb || !_initialized) return;

    final notificationId = taskTitle.hashCode & 0x7fffffff;
    if (_shownNotificationIds.contains(notificationId)) return;
    _shownNotificationIds.add(notificationId);

    const android = AndroidNotificationDetails(
      _focusCompleteChannelId,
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

  /// Schedules the next one-shot daily reminder at [hour]:[minute] local time.
  Future<void> scheduleNextDailyReminder({
    required int hour,
    required int minute,
  }) async {
    if (kIsWeb || !_initialized) return;

    try {
      _ensureTimeZones();
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      const android = AndroidNotificationDetails(
        _dailyReminderChannelId,
        'Daily focus reminders',
        channelDescription: 'Encourages a daily focus session',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      );
      const darwin = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: true,
      );
      const details = NotificationDetails(android: android, iOS: darwin, macOS: darwin);

      await _plugin.zonedSchedule(
        _dailyReminderNotificationId,
        'Time to focus',
        'Start one FocusFlow session today and keep your streak alive.',
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      // Permission denied or platform limitations should not crash the app.
    }
  }

  Future<void> cancelDailyReminder() async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancel(_dailyReminderNotificationId);
    } catch (_) {
      // Best-effort cancellation.
    }
  }
}
