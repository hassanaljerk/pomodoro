/// The five visual skins. A skin changes tokens, radii, fonts and the
/// background treatment; it never changes layout.
///
/// Kept in its own file with no Flutter imports so the settings model can use
/// it without pulling widgets into `domain/`.
enum AppSkin {
  industrial,
  paper,
  glass,
  neon,
  block;

  static AppSkin fromStorage(String? value) {
    return AppSkin.values.firstWhere(
      (AppSkin skin) => skin.name == value,
      orElse: () => AppSkin.industrial,
    );
  }

  bool get isBlock => this == AppSkin.block;

  bool get isGlass => this == AppSkin.glass;

  bool get isNeon => this == AppSkin.neon;

  bool get isPaper => this == AppSkin.paper;
}
