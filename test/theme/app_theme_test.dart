import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/theme/app_look.dart';
import 'package:workout_app/theme/app_theme.dart';

void main() {
  test('dark theme uses the approved palette', () {
    final t = AppTheme.dark();
    expect(t.colorScheme.primary, const Color(0xFFFFB000));
    expect(t.scaffoldBackgroundColor, const Color(0xFF100C08));
    expect(AppLook.hazard.labelFont, 'HomeVideo');
  });

  test('headlines use the condensed font', () {
    final t = AppTheme.dark();
    expect(t.textTheme.headlineMedium!.fontFamily, 'HomeVideo');
    expect(t.textTheme.bodyMedium!.fontFamily, 'HomeVideo');
  });

  const teal = Color(0xff03dac6);

  test('dark secondary roles are not the Material teal', () {
    final c = AppTheme.dark().colorScheme;
    expect(c.secondary, isNot(teal));
    expect(c.secondaryContainer, isNot(teal));
  });

  test('dark outline is not pure white', () {
    final c = AppTheme.dark().colorScheme;
    expect(c.outline, isNot(Colors.white));
    expect(c.outlineVariant, isNot(Colors.white));
  });

  test('dark theme keeps the pinned palette', () {
    final c = AppTheme.dark().colorScheme;
    expect(c.primary, AppLook.hazard.accent);
    expect(c.surface, AppLook.hazard.ink);
    expect(c.tertiary, AppLook.hazard.ok);
    expect(c.secondary, AppLook.hazard.secondary);
    expect(c.error, AppLook.hazard.warn);
    expect(c.surfaceContainer, AppLook.hazard.card);
    expect(c.surfaceContainerHighest, AppLook.hazard.cardRaised);
  });

  test('fonts are declared in the manifest', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: HomeVideo\n'));
  });
}
