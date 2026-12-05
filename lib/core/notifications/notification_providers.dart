import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/notifications/local_notification_service.dart';
import 'package:pomodoro/core/notifications/notification_service.dart';

final Provider<NotificationService> notificationServiceProvider =
    Provider<NotificationService>((ref) => LocalNotificationService());
