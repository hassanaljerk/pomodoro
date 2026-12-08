/// The user's language choice. `system` follows the device.
enum AppLanguage {
  system,
  english,
  arabic;

  static AppLanguage fromStorage(String? value) {
    return AppLanguage.values.firstWhere(
      (AppLanguage language) => language.name == value,
      orElse: () => AppLanguage.system,
    );
  }

  String? get code => switch (this) {
        AppLanguage.system => null,
        AppLanguage.english => 'en',
        AppLanguage.arabic => 'ar',
      };
}

/// The user's appearance choice. `system` follows the device brightness.
enum AppAppearance {
  system,
  dark,
  light;

  static AppAppearance fromStorage(String? value) {
    return AppAppearance.values.firstWhere(
      (AppAppearance value) => value.name == value,
      orElse: () => AppAppearance.system,
    );
  }
}
