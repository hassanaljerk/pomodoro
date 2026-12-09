/// How much work a scene may do per frame.
enum SceneQuality { high, low }

/// What the user asked for: let the app decide, or force a tier.
enum SceneQualityPreference {
  auto,
  high,
  low;

  static SceneQualityPreference fromStorage(String? value) {
    for (final SceneQualityPreference candidate in values) {
      if (candidate.name == value) return candidate;
    }
    return SceneQualityPreference.auto;
  }
}
