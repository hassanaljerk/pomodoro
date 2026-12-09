import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scenes/aurora_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/burning_candle_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/calligraphy_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/cooling_coffee_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/fireflies_jar_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/filling_glass_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/growing_plant_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/hourglass_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/melting_ice_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/mountain_hike_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/moon_night_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/placeholder_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/rain_clearing_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/rising_tide_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/rocket_launch_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/snowy_village_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/solar_eclipse_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/sun_journey_scene.dart';
import 'package:qimmah_visual_effects/src/scenes/train_journey_scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// Every scene the app knows about, in picker order.
///
/// Tasks 6–23 append one scene each. Adding a scene means adding one const
/// instance here and nothing else: the picker, the layer and the tests all read
/// this list.
abstract final class SceneRegistry {
  /// Stored in settings for "a different one each session".
  static const String randomId = 'random';

  /// Stored in settings for "no scene".
  static const String noneId = 'none';

  /// Tasks 6–23 append one entry each. The picker and the layer read this
  /// list, so adding a scene is a one-line change.
  static const List<Scene> all = <Scene>[
    MeltingIceScene(),
    SunJourneyScene(),
    BurningCandleScene(),
    GrowingPlantScene(),
    RisingTideScene(),
    MoonNightScene(),
    RainClearingScene(),
    HourglassScene(),
    SnowyVillageScene(),
    CoolingCoffeeScene(),
    RocketLaunchScene(),
    MountainHikeScene(),
    FirefliesJarScene(),
    CalligraphyScene(),
    SolarEclipseScene(),
    TrainJourneyScene(),
    AuroraScene(),
    FillingGlassScene(),
  ];

  /// Shown when the stored id is unknown (or not written yet): a calm scene
  /// that costs almost nothing, so a fresh install is never a flat colour.
  static const Scene fallback = PlaceholderScene();

  static Scene? byId(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final Scene scene in all) {
      if (scene.id == id) return scene;
    }
    return null;
  }

  /// A stable pick for the day, so "random" is not a strobe on every rebuild.
  static Scene? forDay(DateTime day) {
    if (all.isEmpty) return null;
    return all[(day.year * 373 + day.month * 31 + day.day) % all.length];
  }

  /// The label for a stored id, used by the settings row.
  static String labelFor(String id, SceneLabels l10n) {
    if (id == noneId) return l10n.noScene;
    if (id == randomId) return l10n.randomScene;
    return byId(id)?.name(l10n) ?? l10n.noScene;
  }
}
