import 'package:pomodoro/features/timer/domain/session_type.dart';

/// What the notification layer needs to know. Kept free of Flutter types so it
/// can be implemented by a no-op in tests.
abstract interface class NotificationService {
  Future<void> initialize();

  /// Asks the OS for permission where that is required (Android 13+). Calling
  /// it more than once is harmless.
  Future<void> requestPermission();

  /// Tells the user the phase ended and what comes next.
  Future<void> showPhaseComplete({
    required SessionType finished,
    required SessionType next,
  });

  Future<void> cancelAll();
}

/// Used in tests and on platforms without a notification implementation.
class NoopNotificationService implements NotificationService {
  const NoopNotificationService();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> showPhaseComplete({
    required SessionType finished,
    required SessionType next,
  }) async {}

  @override
  Future<void> cancelAll() async {}
}
