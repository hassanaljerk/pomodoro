/// The phase a scene is being painted for.
///
/// This is the isolated subproject's own copy of the app's session phase. The
/// subproject never imports the production app, so the visual effects can be
/// developed and redesigned independently.
enum ScenePhase {
  focus,
  shortBreak,
  longBreak;

  bool get isBreak => this != ScenePhase.focus;
}
