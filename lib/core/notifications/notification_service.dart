/// What the notification layer needs to know. Kept free of Flutter types so it
/// can be implemented by a no-op in tests.
abstract interface class NotificationService {
  Future<void> initialize();

  /// Asks the OS for permission where that is required (Android 13+). Calling
  /// it more than once is harmless.
  Future<void> requestPermission();

  /// Tells the user the phase ended. The text is localised by the caller,
  /// because the notification layer has no BuildContext.
  Future<void> showPhaseComplete({
    required String title,
    required String body,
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
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancelAll() async {}
}
