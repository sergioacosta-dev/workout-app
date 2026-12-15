import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_look.dart';

/// Hazard Amber palette (dark only).
abstract final class AppPalette {
  static const Color ink = Color(0xFF100C08); // background
  static const Color card = Color(0xFF1C150D); // panel
  static const Color cardRaised = Color(0xFF2A2013);
  static const Color line = Color(0xFF5A4020);
  static const Color accent = Color(0xFFFFB000); // primary
  static const Color secondary = Color(0xFFFF6A3D);
  static const Color warn = Color(0xFFFF3355);
  static const Color text = Color(0xFFFFEACB);
  static const Color mute = Color(0xFFB39A73);
  static const Color onAccent = Color(0xFF1A0F00);
  static const Color ok = Color(0xFF4CC38A);
}

class AppTheme {
  const AppTheme._();

  static const _display = 'HomeVideo';
  static const mono = 'HomeVideo';

  /// Today's look.
  static ThemeData dark() => of(AppThemeId.hazard);

  static ThemeData of(AppThemeId id) => _build(AppLook.of(id));

  static ThemeData _build(AppLook look) {
    final scheme = ColorScheme.fromSeed(
      seedColor: look.accent,
      brightness: look.brightness,
    ).copyWith(
      surface: look.ink,
      surfaceContainerLowest: look.ink,
      surfaceContainerLow: look.card,
      surfaceContainer: look.card,
      surfaceContainerHigh: look.cardRaised,
      surfaceContainerHighest: look.cardRaised,
      primary: look.accent,
      onPrimary: look.onAccent,
      secondary: look.secondary,
      onSecondary: look.onAccent,
      secondaryContainer: look.cardRaised,
      onSecondaryContainer: look.text,
      error: look.warn,
      onSurface: look.text,
      tertiary: look.ok,
      onSurfaceVariant: look.mute,
      outline: look.line,
      outlineVariant: look.line,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      fontFamily: look.bodyFont,
      scaffoldBackgroundColor: scheme.surface,
    );
    TextStyle? display(TextStyle? s) =>
        s?.copyWith(fontFamily: look.labelFont, fontWeight: FontWeight.w700);
    final t = base.textTheme;
    RoundedRectangleBorder shape(double r) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
    return base.copyWith(
      extensions: [look],
      textTheme: t.copyWith(
        displayLarge: display(t.displayLarge),
        displayMedium: display(t.displayMedium),
        displaySmall: display(t.displaySmall),
        headlineLarge: display(t.headlineLarge),
        headlineMedium: display(t.headlineMedium),
        headlineSmall: display(t.headlineSmall),
        titleLarge: display(t.titleLarge),
      ),
      appBarTheme: AppBarTheme(
        systemOverlayStyle: look.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: shape(look.buttonRadius),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: look.accent,
          side: BorderSide(color: look.accent),
          shape: shape(look.buttonRadius),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(look.panelRadius),
          side: BorderSide(color: look.line),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: look.accent.withValues(alpha: 0.2),
      ),
    );
  }
}
