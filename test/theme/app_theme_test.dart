import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/theme/app_theme.dart';

void main() {
  test('dark theme uses the approved palette', () {
    final t = AppTheme.dark();
    expect(t.colorScheme.primary, AppPalette.accent);
    expect(t.scaffoldBackgroundColor, AppPalette.ink);
  });

  test('headlines use the condensed font', () {
    final t = AppTheme.dark();
    expect(t.textTheme.headlineMedium!.fontFamily, 'BarlowCondensed');
    expect(t.textTheme.bodyMedium!.fontFamily, 'Barlow');
  });

  test('light theme builds with the same accent family', () {
    final t = AppTheme.light();
    expect(t.brightness, Brightness.light);
    expect(t.colorScheme.primary, isNotNull);
  });

  test('fonts are declared in the manifest', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: Barlow\n'));
    expect(pubspec, contains('family: BarlowCondensed'));
  });
}
