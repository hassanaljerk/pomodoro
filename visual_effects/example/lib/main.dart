// ignore_for_file: deprecated_member_use
// Flutter 3.50 deprecates the `flutter/material.dart` path; the gallery is a
// development tool, so it stays on Material until the rename settles.
import 'package:flutter/material.dart';
import 'package:qimmah_visual_effects/qimmah_visual_effects.dart';

/// A development gallery for the eighteen isolated scenes.
///
/// It is deliberately separate from the production app: run it with
/// `flutter run` from `visual_effects/example/` while a scene's visual design
/// is being worked on. Nothing here is shipped in QIMMAH yet.
void main() => runApp(const SceneGalleryApp());

class SceneGalleryApp extends StatefulWidget {
  const SceneGalleryApp({super.key});

  @override
  State<SceneGalleryApp> createState() => _SceneGalleryAppState();
}

class _SceneGalleryAppState extends State<SceneGalleryApp> {
  bool _dark = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: _dark ? Brightness.dark : Brightness.light,
        useMaterial3: true,
      ),
      home: Builder(
        builder: (BuildContext context) {
          final SceneTokens tokens =
              _dark ? SceneTokens.dark : SceneTokens.light;
          return Scaffold(
            backgroundColor: tokens.background,
            appBar: AppBar(
              title: const Text('QIMMAH — visual effects'),
              actions: <Widget>[
                IconButton(
                  tooltip: 'Toggle brightness',
                  onPressed: () => setState(() => _dark = !_dark),
                  icon: Icon(_dark ? Icons.light_mode : Icons.dark_mode),
                ),
              ],
            ),
            body: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: SceneRegistry.all.length,
              itemBuilder: (BuildContext context, int index) {
                final Scene scene = SceneRegistry.all[index];
                return _SceneTile(scene: scene, tokens: tokens);
              },
            ),
          );
        },
      ),
    );
  }
}

class _SceneTile extends StatelessWidget {
  const _SceneTile({required this.scene, required this.tokens});

  final Scene scene;
  final SceneTokens tokens;

  @override
  Widget build(BuildContext context) {
    final SceneLabels labels =
        SceneLabels(arabic: Localizations.localeOf(context).languageCode == 'ar');
    return GestureDetector(
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (BuildContext context) =>
              _SceneDetail(scene: scene, tokens: tokens),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SceneStage(
                scene: scene,
                progress: scene.thumbnailProgress,
                tokens: tokens,
                running: false,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            scene.name(labels),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: tokens.ink, fontSize: 13),
          ),
          Text(
            scene.id,
            style: TextStyle(color: tokens.muted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _SceneDetail extends StatefulWidget {
  const _SceneDetail({required this.scene, required this.tokens});

  final Scene scene;
  final SceneTokens tokens;

  @override
  State<_SceneDetail> createState() => _SceneDetailState();
}

class _SceneDetailState extends State<_SceneDetail> {
  double _progress = 0;
  bool _running = true;
  bool _break = false;

  @override
  void initState() {
    super.initState();
    _ticker();
  }

  /// Advances the progress while playing, so the scene moves at 60fps.
  void _ticker() {
    Future<void>.delayed(const Duration(milliseconds: 16), () {
      if (!mounted) return;
      if (_running) {
        setState(() {
          _progress += 1 / (60 * 20);
          if (_progress >= 1) _progress = 0;
        });
      }
      _ticker();
    });
  }

  @override
  Widget build(BuildContext context) {
    final SceneLabels labels =
        SceneLabels(arabic: Localizations.localeOf(context).languageCode == 'ar');
    return Scaffold(
      backgroundColor: widget.tokens.background,
      appBar: AppBar(title: Text(widget.scene.name(labels))),
      body: Column(
        children: <Widget>[
          Expanded(
            child: SceneStage(
              scene: widget.scene,
              progress: _progress,
              tokens: widget.tokens,
              running: _running,
              phase: _break ? ScenePhase.shortBreak : ScenePhase.focus,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                Slider(
                  value: _progress,
                  onChanged: (double value) => setState(() => _progress = value),
                ),
                Row(
                  children: <Widget>[
                    IconButton.filledTonal(
                      onPressed: () => setState(() => _running = !_running),
                      icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Break'),
                      selected: _break,
                      onSelected: (bool value) => setState(() => _break = value),
                    ),
                    const Spacer(),
                    Text(
                      '${(_progress * 100).round()}%',
                      style: TextStyle(color: widget.tokens.ink),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
