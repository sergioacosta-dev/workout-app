import 'package:flutter/material.dart';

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

  static const _display = 'BarlowCondensed';
  static const mono = 'ShareTechMono';

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(
      seedColor: AppPalette.accent,
      brightness: Brightness.dark,
    ).copyWith(
      surface: AppPalette.ink,
      surfaceContainerLowest: AppPalette.ink,
      surfaceContainerLow: AppPalette.card,
      surfaceContainer: AppPalette.card,
      surfaceContainerHigh: AppPalette.cardRaised,
      surfaceContainerHighest: AppPalette.cardRaised,
      primary: AppPalette.accent,
      onPrimary: AppPalette.onAccent,
      secondary: AppPalette.secondary,
      onSecondary: AppPalette.onAccent,
      secondaryContainer: AppPalette.cardRaised,
      onSecondaryContainer: AppPalette.text,
      error: AppPalette.warn,
      onSurface: AppPalette.text,
      tertiary: AppPalette.ok,
      onSurfaceVariant: AppPalette.mute,
      outline: AppPalette.line,
      outlineVariant: AppPalette.line,
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      fontFamily: 'Barlow',
      scaffoldBackgroundColor: scheme.surface,
    );
    TextStyle? display(TextStyle? s) =>
        s?.copyWith(fontFamily: _display, fontWeight: FontWeight.w700);
    final t = base.textTheme;
    return base.copyWith(
      textTheme: t.copyWith(
        displayLarge: display(t.displayLarge),
        displayMedium: display(t.displayMedium),
        displaySmall: display(t.displaySmall),
        headlineLarge: display(t.headlineLarge),
        headlineMedium: display(t.headlineMedium),
        headlineSmall: display(t.headlineSmall),
        titleLarge: display(t.titleLarge),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: AppPalette.accent,
          side: const BorderSide(color: AppPalette.accent),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: AppPalette.line),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: AppPalette.accent.withValues(alpha: 0.2),
      ),
    );
  }
}
