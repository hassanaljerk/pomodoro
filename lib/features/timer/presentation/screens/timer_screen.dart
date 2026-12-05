import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_button.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/ring_progress.dart';

/// The timer tab.
///
/// The countdown here is deliberately local UI state so the controls are real
/// and reviewable. Task 4 replaces it with the pure `TimerEngine` and Task 5
/// persists it; the layout should survive that swap unchanged.
class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  static const int _focusSeconds = 25 * 60;
  static const int _breakSeconds = 5 * 60;
  static const int _cycleLength = 4;

  Timer? _ticker;
  bool _running = false;
  bool _isFocus = true;
  int _remaining = _focusSeconds;
  int _completed = 0;

  int get _phaseSeconds => _isFocus ? _focusSeconds : _breakSeconds;

  double get _progress =>
      _phaseSeconds == 0 ? 0 : 1 - (_remaining / _phaseSeconds);

  String get _timeLabel {
    final int minutes = _remaining ~/ 60;
    final int seconds = _remaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get _phaseLabel => _isFocus ? 'Focus' : 'Short break';

  String get _actionLabel {
    if (_running) return 'Pause';
    return _remaining == _phaseSeconds ? 'Start' : 'Resume';
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_running) {
      _ticker?.cancel();
      setState(() => _running = false);
      return;
    }

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    setState(() => _running = true);
  }

  void _tick() {
    if (!mounted) return;
    setState(() {
      if (_remaining > 0) {
        _remaining -= 1;
      }
      if (_remaining == 0) {
        _advancePhase();
      }
    });
  }

  void _advancePhase() {
    if (_isFocus) {
      if (_completed < _cycleLength) _completed += 1;
      _isFocus = false;
      _remaining = _breakSeconds;
    } else {
      _isFocus = true;
      _remaining = _focusSeconds;
      if (_completed >= _cycleLength) _completed = 0;
    }
  }

  void _reset() {
    _ticker?.cancel();
    setState(() {
      _running = false;
      _remaining = _phaseSeconds;
    });
  }

  void _skip() {
    setState(_advancePhase);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const ValueKey<String>('timer-screen'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x3,
        AppSpacing.x2,
        AppSpacing.x3,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Text('Pomodoro', style: AppTextStyles.overline),
              const Spacer(),
              _CycleTicks(completed: _completed, total: _cycleLength),
            ],
          ),
          const Spacer(flex: 2),
          Center(
            child: RingProgress(
              progress: _progress,
              size: 252,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(_timeLabel, style: AppTextStyles.display),
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    _phaseLabel,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(flex: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              GhostIconButton(
                icon: AppIconType.reset,
                onTap: _reset,
                label: 'Reset session',
              ),
              const SizedBox(width: AppSpacing.x3),
              AppButton(label: _actionLabel, onTap: _toggle),
              const SizedBox(width: AppSpacing.x3),
              GhostIconButton(
                icon: AppIconType.skip,
                onTap: _skip,
                label: 'Skip to next phase',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x3),
        ],
      ),
    );
  }
}

/// Four dots: how far through the cycle you are. The content really is a
/// sequence, so the marker is information rather than decoration.
class _CycleTicks extends StatelessWidget {
  const _CycleTicks({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < total; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            width: 6,
            height: 6,
            margin: EdgeInsets.only(right: i == total - 1 ? 0 : AppSpacing.x1),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < completed ? AppColors.accent : const Color(0x00000000),
              border: Border.all(
                color: i < completed ? AppColors.accent : AppColors.borderStrong,
                width: AppSpacing.hairline,
              ),
            ),
          ),
      ],
    );
  }
}
