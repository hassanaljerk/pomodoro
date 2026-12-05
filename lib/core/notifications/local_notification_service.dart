import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pomodoro/core/constants/app_constants.dart';
import 'package:pomodoro/core/notifications/notification_service.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';

/// Android notifications for phase changes.
///
/// Every platform call is wrapped: a missing plugin (tests, desktop) or a
/// denied permission must never interrupt the timer.
class LocalNotificationService implements NotificationService {
  LocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  bool _initialized = false;
  bool _permissionRequested = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    const AndroidInitializationSettings android =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings =
        InitializationSettings(android: android);

    try {
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (_) {
      return;
    }
  }

  @override
  Future<void> requestPermission() async {
    if (_permissionRequested) return;
    _permissionRequested = true;

    await initialize();

    try {
      final AndroidFlutterLocalNotificationsPlugin? android =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
    } catch (_) {
      return;
    }
  }

  @override
  Future<void> showPhaseComplete({
    required SessionType finished,
    required SessionType next,
  }) async {
    await initialize();

    final String title = finished == SessionType.focus
        ? 'Focus session complete'
        : 'Break over';

    final String body;
    if (next == SessionType.focus) {
      body = 'Ready for the next focus session?';
    } else if (next == SessionType.longBreak) {
      body = 'Take a long break — you earned it.';
    } else {
      body = 'Take a short break.';
    }

    const AndroidNotificationDetails details = AndroidNotificationDetails(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      channelDescription: 'Alerts when a timer phase ends',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      playSound: true,
    );

    try {
      await _plugin.show(
        0,
        title,
        body,
        const NotificationDetails(android: details),
      );
    } catch (_) {
      return;
    }
  }

  @override
  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {
      return;
    }
  }
}
