import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pomodoro/core/constants/app_constants.dart';
import 'package:pomodoro/core/notifications/notification_service.dart';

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
    required String title,
    required String body,
  }) async {
    await initialize();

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
  Future<void> showOngoing({
    required String title,
    required String body,
    required DateTime endsAt,
  }) async {
    await initialize();

    final AndroidNotificationDetails details = AndroidNotificationDetails(
      AppConstants.ongoingChannelId,
      AppConstants.ongoingChannelName,
      channelDescription: 'Counts down while a phase is running',
      importance: Importance.low,
      priority: Priority.low,
      category: AndroidNotificationCategory.stopwatch,
      ongoing: true,
      autoCancel: false,
      onlyAlertOnce: true,
      showWhen: true,
      when: endsAt.millisecondsSinceEpoch,
      usesChronometer: true,
      chronometerCountDown: true,
      playSound: false,
      enableVibration: false,
    );

    try {
      await _plugin.show(
        1,
        title,
        body,
        NotificationDetails(android: details),
      );
    } catch (_) {
      return;
    }
  }

  @override
  Future<void> cancelOngoing() async {
    try {
      await _plugin.cancel(1);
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
