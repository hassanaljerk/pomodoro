/// Bilingual labels for the scene gallery.
///
/// The production app used generated localisations. The isolated subproject
/// keeps the same two languages but owns its strings, so it has no dependency
/// on the app's ARB pipeline.
class SceneLabels {
  const SceneLabels({this.arabic = false});

  final bool arabic;

  String get scene => arabic ? 'المشهد' : 'Scene';
  String get background => arabic ? 'الخلفية' : 'Background';
  String get chooseScene => arabic ? 'اختر مشهدًا' : 'Choose a scene';
  String get randomScene => arabic ? 'عشوائي كل جلسة' : 'Random each session';
  String get noScene => arabic ? 'بلا مشهد' : 'None';

  String get sceneMeltingIce => arabic ? 'الجليد الذائب' : 'Melting ice';
  String get sceneSunJourney => arabic ? 'رحلة الشمس' : 'Sun journey';
  String get sceneBurningCandle => arabic ? 'الشمعة' : 'Burning candle';
  String get sceneGrowingPlant => arabic ? 'النبتة' : 'Growing plant';
  String get sceneRisingTide => arabic ? 'المد' : 'Rising tide';
  String get sceneMoonNight => arabic ? 'ليل القمر' : 'Moon night';
  String get sceneRainClearing => arabic ? 'انحسار المطر' : 'Rain clearing';
  String get sceneHourglass => arabic ? 'الساعة الرملية' : 'Hourglass';
  String get sceneSnowyVillage => arabic ? 'القرية الثلجية' : 'Snowy village';
  String get sceneCoolingCoffee => arabic ? 'القهوة' : 'Cooling coffee';
  String get sceneRocketLaunch => arabic ? 'الصاروخ' : 'Rocket launch';
  String get sceneMountainHike => arabic ? 'تسلق الجبل' : 'Mountain hike';
  String get sceneFirefliesJar => arabic ? 'اليراعات' : 'Fireflies in a jar';
  String get sceneCalligraphy => arabic ? 'الخط العربي' : 'Calligraphy';
  String get sceneSolarEclipse => arabic ? 'الكسوف' : 'Solar eclipse';
  String get sceneTrainJourney => arabic ? 'القطار' : 'Train journey';
  String get sceneAurora => arabic ? 'الشفق القطبي' : 'Aurora';
  String get sceneFillingGlass => arabic ? 'الكأس' : 'Filling glass';
}
