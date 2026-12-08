import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/app.dart';
import 'package:pomodoro/core/notifications/local_notification_service.dart';
import 'package:pomodoro/core/notifications/notification_providers.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/data/prefs_settings_repository.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The activity log formats dates with intl, which needs its symbols loaded
  // before the first frame. Both supported languages, offline.
  await initializeDateFormatting('en');
  await initializeDateFormatting('ar');

  // Settings are read before the first frame so the timer starts on the user's
  // real durations instead of flashing the defaults.
  final PrefsSettingsRepository settingsRepository = PrefsSettingsRepository();
  final PomodoroSettings settings = await settingsRepository.load();

  // Creating the notification channel early means the first phase end is not
  // delayed by plugin start-up.
  final LocalNotificationService notifications = LocalNotificationService();
  await notifications.initialize();

  runApp(
    ProviderScope(
      overrides: <Override>[
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
        initialSettingsProvider.overrideWithValue(settings),
        notificationServiceProvider.overrideWithValue(notifications),
      ],
      child: const PomodoroApp(),
    ),
  );
}
