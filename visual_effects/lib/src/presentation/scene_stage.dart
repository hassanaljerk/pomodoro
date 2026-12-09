import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_phase.dart';
import 'package:qimmah_visual_effects/src/scene_quality.dart';
import 'package:qimmah_visual_effects/src/scene_tokens.dart';

/// Hosts one [Scene] and keeps its progress smooth between the host's
/// one-second snapshots.
///
/// One ticker, one `RepaintBoundary`, and a painter that reads a
/// [ValueNotifier] through `CustomPainter.repaint`, so a frame repaints the
/// canvas without rebuilding a single widget. The ticker only runs while the
/// scene is marked running, the app is in the foreground and motion is allowed.
///
/// This is the isolated subproject's copy of the production `SceneView`: the
/// only change is that the tokens arrive as a parameter instead of coming from
/// the app's `InheritedWidget`.
class SceneStage extends StatefulWidget {
  const SceneStage({
    super.key,
    required this.scene,
    required this.progress,
    required this.tokens,
    this.phase = ScenePhase.focus,
    this.running = true,
    this.quality = SceneQuality.high,
    this.reduceMotion = false,
    this.seed = 0,
    this.scrim = 0.32,
    this.onFrame,
  });

  final Scene scene;

  /// The host's own progress, updated about once a second.
  final double progress;

  final SceneTokens tokens;
  final ScenePhase phase;
  final bool running;
  final SceneQuality quality;
  final bool reduceMotion;
  final int seed;

  /// How much background colour to lay over the scene, for legibility.
  final double scrim;

  /// Reports the wall time between frames, for the auto quality tier.
  final ValueChanged<Duration>? onFrame;

  @override
  State<SceneStage> createState() => _SceneStageState();
}

class _SceneStageState extends State<SceneStage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_tick);

  final ValueNotifier<double> _progress = ValueNotifier<double>(0);
  final SceneCache _cache = SceneCache();

  double _from = 0;
  double _to = 0;
  Duration _elapsed = Duration.zero;
  Duration _changedAt = Duration.zero;
  Duration _lastTick = Duration.zero;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _from = _to = widget.progress;
    _progress.value = widget.progress;
    _sync();
  }

  @override
  void didUpdateWidget(SceneStage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.progress != _to) {
      // A jump bigger than half the phase is a reset or a new phase: do not
      // sweep across the whole dial, just start again from there.
      final double jump = (widget.progress - _to).abs();
      _from = jump > 0.4 ? widget.progress : _progress.value;
      _to = widget.progress;
      _changedAt = _ticker.isActive ? _elapsed : Duration.zero;
      if (!_ticker.isActive) _progress.value = _to;
    }

    // A new skin or a new scene changes every colour and path a scene caches.
    if (oldWidget.tokens != widget.tokens || oldWidget.scene != widget.scene) {
      _cache.clear();
    }

    if (oldWidget.running != widget.running ||
        oldWidget.reduceMotion != widget.reduceMotion) {
      _sync();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final bool foreground = state == AppLifecycleState.resumed;
    if (foreground == _foreground) return;
    _foreground = foreground;
    _sync();
  }

  void _sync() {
    final bool shouldRun =
        widget.running && !widget.reduceMotion && _foreground;

    if (shouldRun && !_ticker.isActive) {
      _elapsed = Duration.zero;
      _changedAt = Duration.zero;
      _lastTick = Duration.zero;
      _ticker.start();
    } else if (!shouldRun && _ticker.isActive) {
      _ticker.stop();
      _progress.value = _to;
    } else if (!shouldRun) {
      _progress.value = _to;
    }
  }

  void _tick(Duration elapsed) {
    _elapsed = elapsed;
    final double seconds =
        (elapsed - _changedAt).inMicroseconds / Duration.microsecondsPerSecond;
    final double t = seconds.clamp(0.0, 1.0);
    _progress.value = _from + (_to - _from) * t;

    if (_lastTick != Duration.zero && widget.onFrame != null) {
      widget.onFrame!(elapsed - _lastTick);
    }
    _lastTick = elapsed;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeOutCubic,
        child: CustomPaint(
          key: ValueKey<String>(widget.scene.id),
          painter: _ScenePainter(
            scene: widget.scene,
            tokens: widget.tokens,
            phase: widget.phase,
            quality: widget.quality,
            reduceMotion: widget.reduceMotion,
            seed: widget.seed,
            scrim: widget.scrim,
            progress: _progress,
            cache: _cache,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.scene,
    required this.tokens,
    required this.phase,
    required this.quality,
    required this.reduceMotion,
    required this.seed,
    required this.scrim,
    required this.progress,
    required this.cache,
  }) : super(repaint: progress);

  final Scene scene;
  final SceneTokens tokens;
  final ScenePhase phase;
  final SceneQuality quality;
  final bool reduceMotion;
  final int seed;
  final double scrim;
  final ValueNotifier<double> progress;
  final SceneCache cache;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final SceneState state = SceneState(
      progress: progress.value,
      phase: phase,
      running: true,
      tokens: tokens,
      quality: quality,
      reduceMotion: reduceMotion,
      seed: seed,
    );

    cache.beginFrame(size);
    scene.paint(canvas, size, state, cache);

    if (scrim > 0) {
      // A vignette rather than a flat wash: the centre — where the dial and the
      // numerals live — is calmed the most, the edges keep their colour.
      final Rect rect = Offset.zero & size;
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: Alignment.center,
            radius: 0.9,
            colors: <Color>[
              tokens.background.withValues(alpha: (scrim + 0.28).clamp(0, 1)),
              tokens.background.withValues(alpha: scrim * 0.45),
            ],
          ).createShader(rect),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) {
    return old.scene != scene ||
        old.tokens != tokens ||
        old.phase != phase ||
        old.quality != quality ||
        old.reduceMotion != reduceMotion ||
        old.seed != seed ||
        old.scrim != scrim;
  }
}
