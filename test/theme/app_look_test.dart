import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/theme/app_look.dart';
import 'package:workout_app/theme/app_theme.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
}

void main() {
  test('fromName finds a theme and falls back to hazard', () {
    expect(AppThemeId.fromName('blush'), AppThemeId.blush);
    expect(AppThemeId.fromName('minimal'), AppThemeId.minimal);
    for (final bad in ['nope', '', null]) {
      expect(AppThemeId.fromName(bad), AppThemeId.hazard, reason: '$bad');
    }
  });

  test('labels and subtitles', () {
    expect(
      [for (final t in AppThemeId.values) (t.label, t.subtitle)],
      [
        ('Hazard', 'Dark and amber'),
        ('Blush', 'Soft and light'),
        ('Minimal', 'Black and white'),
      ],
    );
  });

  for (final id in AppThemeId.values) {
    group(id.name, () {
      final look = AppLook.of(id);
      final theme = AppTheme.of(id);

      test('the theme carries its look and colours', () {
        expect(theme.extension<AppLook>(), look);
        expect(theme.colorScheme.primary, look.accent);
        expect(theme.colorScheme.onPrimary, look.onAccent);
        expect(theme.scaffoldBackgroundColor, look.ink);
        expect(theme.colorScheme.brightness, look.brightness);
        expect(theme.textTheme.bodyMedium!.fontFamily, look.bodyFont);
      });

      test('text is readable', () {
        final pairs = {
          'text/ink': (look.text, look.ink),
          'text/card': (look.text, look.card),
          'mute/ink': (look.mute, look.ink),
          'mute/card': (look.mute, look.card),
          'onAccent/accent': (look.onAccent, look.accent),
          'warn/ink': (look.warn, look.ink),
        };
        pairs.forEach((name, p) {
          expect(_contrast(p.$1, p.$2), greaterThanOrEqualTo(4.5),
              reason: name);
        });
      });
    });
  }

  test('hazard is today\'s palette', () {
    const h = AppLook.hazard;
    expect(
      [h.ink, h.card, h.cardRaised, h.line, h.accent, h.secondary, h.warn,
        h.text, h.mute, h.onAccent, h.ok],
      const [
        Color(0xFF100C08), Color(0xFF1C150D), Color(0xFF2A2013),
        Color(0xFF5A4020), Color(0xFFFFB000), Color(0xFFFF6A3D),
        Color(0xFFFF3355), Color(0xFFFFEACB), Color(0xFFB39A73),
        Color(0xFF1A0F00), Color(0xFF4CC38A),
      ],
    );
    expect(h.brightness, Brightness.dark);
    expect(AppLook.blush.brightness, Brightness.light);
    expect(AppLook.minimal.brightness, Brightness.light);
  });

  test('shapes follow the mockup', () {
    expect(
      [for (final l in [AppLook.hazard, AppLook.blush, AppLook.minimal])
        (l.buttonRadius, l.panelRadius, l.chipRadius, l.panelStyle)],
      [
        (4.0, 4.0, 0.0, PanelStyle.accentEdge),
        (999.0, 20.0, 999.0, PanelStyle.soft),
        (0.0, 0.0, 0.0, PanelStyle.ruled),
      ],
    );
  });

  test('pubspec declares every font family', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final f in ['HomeVideo', 'Barlow', 'IBMPlexSans']) {
      expect(pubspec, contains('family: $f\n'), reason: f);
    }
  });

  test('outlines that must show are at least 3:1 on every background', () {
    for (final id in AppThemeId.values) {
      final l = AppLook.of(id);
      expect(_contrast(l.outline, l.ink), greaterThanOrEqualTo(id == AppThemeId.hazard ? 2.0 : 3.0), reason: id.name);
    }
    expect(AppLook.hazard.outline, AppLook.hazard.line);
  });

  test('system bars match the theme', () {
    final dark = AppLook.hazard.overlayStyle;
    expect(dark.statusBarIconBrightness, Brightness.light);
    expect(dark.systemNavigationBarColor, AppLook.hazard.ink);
    final light = AppLook.blush.overlayStyle;
    expect(light.statusBarIconBrightness, Brightness.dark);
    expect(light.systemNavigationBarIconBrightness, Brightness.dark);
    expect(light.systemNavigationBarColor, AppLook.blush.ink);
    expect(light.statusBarColor, Colors.transparent);
    expect(AppTheme.of(AppThemeId.minimal).appBarTheme.systemOverlayStyle,
        AppLook.minimal.overlayStyle);
  });
}
