// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:pomodoro/core/design/app_motion.dart';
import 'package:pomodoro/core/design/app_tokens.dart';

/// The type scale, built from the tokens.
///
/// Four roles plus the numeral. Hierarchy is size, weight and opacity, never
/// rules or boxes. Arabic gets no negative tracking: it would pull the joined
/// letters apart.
@immutable
class AppType {
  const AppType(this.tokens, {required this.arabic});

  final AppTokens tokens;
  final bool arabic;

  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  double get _tight => arabic ? 0 : -0.4;

  /// The timer numeral: thin, large, tabular.
  TextStyle get display => TextStyle(
        fontFamily: tokens.fontHeading,
        fontSize: 84,
        height: 0.98,
        fontWeight: FontWeight.w200,
        letterSpacing: arabic ? 0 : -2.5,
        color: tokens.ink,
        fontFeatures: _tabular,
      );

  TextStyle get title => TextStyle(
        fontFamily: tokens.fontHeading,
        fontSize: 24,
        height: 1.2,
        fontWeight: FontWeight.w500,
        letterSpacing: _tight,
        color: tokens.ink,
      );

  TextStyle get subtitle => TextStyle(
        fontFamily: tokens.fontHeading,
        fontSize: 17,
        height: 1.3,
        fontWeight: FontWeight.w400,
        letterSpacing: _tight,
        color: tokens.ink,
      );

  TextStyle get body => TextStyle(
        fontFamily: tokens.fontBody,
        fontSize: 15,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: tokens.inkSoft,
      );

  TextStyle get label => TextStyle(
        fontFamily: tokens.fontBody,
        fontSize: 13,
        height: 1.2,
        fontWeight: FontWeight.w500,
        letterSpacing: arabic ? 0 : 0.1,
        color: tokens.ink,
      );

  TextStyle get caption => TextStyle(
        fontFamily: tokens.fontBody,
        fontSize: 12,
        height: 1.35,
        fontWeight: FontWeight.w400,
        letterSpacing: arabic ? 0 : 0.15,
        color: tokens.muted,
      );

  /// The quiet screen eyebrow.
  TextStyle get overline => TextStyle(
        fontFamily: tokens.fontBody,
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w500,
        letterSpacing: arabic ? 0.4 : 1.1,
        color: tokens.muted,
      );

  /// A small number: stats, counts, durations.
  TextStyle get numeral => TextStyle(
        fontFamily: tokens.fontHeading,
        fontSize: 26,
        height: 1.05,
        fontWeight: FontWeight.w300,
        letterSpacing: arabic ? 0 : -0.6,
        color: tokens.ink,
        fontFeatures: _tabular,
      );

  TextStyle get button => TextStyle(
        fontFamily: tokens.fontBody,
        fontSize: 15,
        height: 1.1,
        fontWeight: FontWeight.w500,
        letterSpacing: arabic ? 0 : 0.2,
        color: tokens.onAccent,
      );
}

/// The resolved theme for one frame: tokens + type + direction.
@immutable
class AppThemeData {
  const AppThemeData({
    required this.tokens,
    required this.type,
    required this.arabic,
    this.reduceMotion = false,
  });

  final AppTokens tokens;
  final AppType type;
  final bool arabic;

  /// The user's `reduce motion` setting, exposed to every widget so no screen
  /// has to read the settings provider just to slow an animation down.
  final bool reduceMotion;
}

/// Provides [AppThemeData] to the tree.
class AppThemeScope extends InheritedWidget {
  const AppThemeScope({
    super.key,
    required this.data,
    required super.child,
  });

  final AppThemeData data;

  static AppThemeData of(BuildContext context) {
    final AppThemeScope? scope =
        context.dependOnInheritedWidgetOfExactType<AppThemeScope>();
    assert(scope != null, 'AppThemeScope is missing above this widget');
    return scope!.data;
  }

  @override
  bool updateShouldNotify(AppThemeScope oldWidget) {
    return oldWidget.data.tokens != data.tokens ||
        oldWidget.data.arabic != data.arabic ||
        oldWidget.data.reduceMotion != data.reduceMotion;
  }
}

extension AppThemeX on BuildContext {
  AppThemeData get app => AppThemeScope.of(this);

  AppTokens get tokens => app.tokens;

  AppType get type => app.type;

  bool get isArabic => app.arabic;

  bool get reduceMotion => app.reduceMotion;

  /// A duration that collapses to zero under reduced motion.
  Duration motion(Duration value) => AppMotion.respect(value, reduceMotion);
}

/// Tweens every token change (mode accent, light/dark, skin) over 500ms.
///
/// The whole subtree rebuilds during the tween, which is why it is short and
/// only runs when the mode actually changes.
class AnimatedAppTheme extends StatefulWidget {
  const AnimatedAppTheme({
    super.key,
    required this.tokens,
    required this.arabic,
    required this.child,
    this.reduceMotion = false,
  });

  final AppTokens tokens;
  final bool arabic;
  final Widget child;
  final bool reduceMotion;

  @override
  State<AnimatedAppTheme> createState() => _AnimatedAppThemeState();
}

class _AnimatedAppThemeState extends State<AnimatedAppTheme>
    with SingleTickerProviderStateMixin {
  late AppTokens _from = widget.tokens;
  late AppTokens _to = widget.tokens;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.accent,
    value: 1,
  );

  @override
  void didUpdateWidget(AnimatedAppTheme oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tokens != _to) {
      final bool skinChanged = widget.tokens.skin != _to.skin;
      _from = _current();
      _to = widget.tokens;
      _controller.duration = AppMotion.respect(
        skinChanged ? AppMotion.skin : AppMotion.accent,
        widget.reduceMotion,
      );
      _controller.forward(from: 0);
    }
  }

  AppTokens _current() {
    if (_controller.value >= 1) return _to;
    return AppTokens.lerp(
      _from,
      _to,
      Curves.easeOutCubic.transform(_controller.value),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final AppTokens tokens = _current();
        return AppThemeScope(
          data: AppThemeData(
            tokens: tokens,
            type: AppType(tokens, arabic: widget.arabic),
            arabic: widget.arabic,
            reduceMotion: widget.reduceMotion,
          ),
          child: child!,
        );
      },
      child: widget.child,
    );
  }
}

/// The accent as a `ThemeExtension`, so Material's own widgets (dialogs, text
/// fields, the keyboard toolbar) follow the current mode.
@immutable
class AppAccent extends ThemeExtension<AppAccent> {
  const AppAccent({required this.color, required this.onColor});

  final Color color;
  final Color onColor;

  @override
  AppAccent copyWith({Color? color, Color? onColor}) {
    return AppAccent(
      color: color ?? this.color,
      onColor: onColor ?? this.onColor,
    );
  }

  @override
  AppAccent lerp(ThemeExtension<AppAccent>? other, double t) {
    if (other is! AppAccent) return this;
    return AppAccent(
      color: Color.lerp(color, other.color, t)!,
      onColor: Color.lerp(onColor, other.onColor, t)!,
    );
  }
}

/// Material's theme, built only from the tokens. Material is here for behaviour
/// (dialogs, sheets, text fields); nothing visible should look like Material.
ThemeData buildMaterialTheme(AppTokens t, AppType type) {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: t.accent,
    brightness: t.brightness,
  ).copyWith(
    primary: t.accent,
    onPrimary: t.onAccent,
    surface: t.surface,
    onSurface: t.ink,
    surfaceContainerHighest: t.surfaceRaised,
    outline: t.hairline,
    outlineVariant: t.hairline,
    error: const Color(0xFFCF4B4B),
    onError: const Color(0xFFFFFFFF),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: t.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.background,
    canvasColor: t.surface,
    dividerColor: t.hairline,
    disabledColor: t.muted,
    splashFactory: NoSplash.splashFactory,
    highlightColor: const Color(0x00000000),
    hoverColor: const Color(0x00000000),
    extensions: <ThemeExtension<dynamic>>[
      AppAccent(color: t.accent, onColor: t.onAccent),
    ],
    textTheme: TextTheme(
      bodyLarge: type.body,
      bodyMedium: type.body,
      titleMedium: type.title,
      titleSmall: type.subtitle,
      labelLarge: type.label,
      labelSmall: type.caption,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: t.accent,
      selectionColor: t.accentSoft,
      selectionHandleColor: t.accent,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Color(0x00000000),
      modalBackgroundColor: Color(0x00000000),
      elevation: 0,
      modalElevation: 0,
      shape: RoundedRectangleBorder(),
    ),
  );
}
