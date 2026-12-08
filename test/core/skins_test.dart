import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_skin.dart';
import 'package:pomodoro/core/design/app_tokens.dart';

/// WCAG relative contrast between two opaque colours.
double contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('skins', () {
    test('every skin resolves in both brightnesses', () {
      for (final AppSkin skin in AppSkin.values) {
        for (final Brightness brightness in Brightness.values) {
          final AppTokens tokens = AppTokens.base(skin, brightness);
          expect(tokens.skin, skin);
          expect(tokens.brightness, brightness);
          expect(tokens.radius, greaterThan(0));
          expect(tokens.borderWidth, greaterThan(0));
        }
      }
    });

    test('each skin has its own shape, not just its own colours', () {
      double radiusOf(AppSkin skin) =>
          AppTokens.base(skin, Brightness.dark).radius;

      expect(radiusOf(AppSkin.industrial), 4);
      expect(radiusOf(AppSkin.paper), 2);
      expect(radiusOf(AppSkin.glass), 18);
      expect(radiusOf(AppSkin.neon), 6);
      expect(radiusOf(AppSkin.block), 4);

      // The five radii are what make the skins read as different objects.
      final Set<double> radii =
          AppSkin.values.map(radiusOf).toSet();
      expect(radii.length, greaterThanOrEqualTo(4));
    });

    test('block is the only skin with a border and a shadow', () {
      final AppTokens block = AppTokens.base(AppSkin.block, Brightness.light);
      expect(block.borderWidth, 3);
      expect(block.hasShadow, isTrue);

      for (final AppSkin skin in AppSkin.values) {
        if (skin == AppSkin.block) continue;
        final AppTokens tokens = AppTokens.base(skin, Brightness.light);
        expect(tokens.borderWidth, 1, reason: '$skin');
        expect(tokens.hasShadow, isFalse, reason: '$skin');
      }
    });

    test('paper writes in Amiri, neon and block in Reem Kufi', () {
      expect(
        AppTokens.base(AppSkin.paper, Brightness.dark).fontHeading,
        AppFonts.amiri,
      );
      expect(
        AppTokens.base(AppSkin.neon, Brightness.dark).fontHeading,
        AppFonts.kufi,
      );
      expect(
        AppTokens.base(AppSkin.block, Brightness.dark).fontHeading,
        AppFonts.kufi,
      );
      expect(
        AppTokens.base(AppSkin.industrial, Brightness.dark).fontHeading,
        AppFonts.plex,
      );
    });

    test('ink and muted stay readable on every skin', () {
      for (final AppSkin skin in AppSkin.values) {
        for (final Brightness brightness in Brightness.values) {
          final AppTokens tokens = AppTokens.base(skin, brightness);
          expect(
            contrast(tokens.ink, tokens.background),
            greaterThanOrEqualTo(7),
            reason: '${skin.name}/$brightness ink',
          );
          expect(
            contrast(tokens.muted, tokens.background),
            greaterThanOrEqualTo(4.5),
            reason: '${skin.name}/$brightness muted',
          );
        }
      }
    });

    test('the accent never disappears into the page', () {
      for (final AppSkin skin in AppSkin.values) {
        for (final Brightness brightness in Brightness.values) {
          final AppTokens tokens = AppTokens.base(skin, brightness);
          // A 1px hairline must never be the same as the page.
          expect(tokens.hairline, isNot(tokens.background), reason: skin.name);
          // The accent is a mode colour: it has to read against the page.
          expect(
            contrast(tokens.accent, tokens.background),
            greaterThanOrEqualTo(2.5),
            reason: '${skin.name}/$brightness accent',
          );
        }
      }
    });

    test('lerp walks from one skin to the other and lands exactly', () {
      final AppTokens a = AppTokens.base(AppSkin.industrial, Brightness.dark);
      final AppTokens b = AppTokens.base(AppSkin.glass, Brightness.dark);

      expect(AppTokens.lerp(a, b, 0), a);
      expect(AppTokens.lerp(a, b, 1), b);

      final AppTokens mid = AppTokens.lerp(a, b, 0.5);
      expect(mid.radius, closeTo((a.radius + b.radius) / 2, 0.001));
      expect(mid.background, isNot(a.background));
      expect(mid.background, isNot(b.background));
    });

    test('a stored skin name round trips and unknown names fall back', () {
      for (final AppSkin skin in AppSkin.values) {
        expect(AppSkin.fromStorage(skin.name), skin);
      }
      expect(AppSkin.fromStorage('vaporwave'), AppSkin.industrial);
      expect(AppSkin.fromStorage(null), AppSkin.industrial);
    });

    test('the palette still matches the agreed values', () {
      expect(AppColors.background, const Color(0xFF0F1115));
      expect(AppColors.accent, const Color(0xFF6366F1));
    });
  });
}
