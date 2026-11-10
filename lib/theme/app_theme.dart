import 'package:flutter/material.dart';

/// Approved dark-first palette.
abstract final class AppPalette {
  static const Color ink = Color(0xFF0F131B);
  static const Color card = Color(0xFF1A202C);
  static const Color cardRaised = Color(0xFF232B3A);
  static const Color mute = Color(0xFF8C95A6);
  static const Color accent = Color(0xFFFF6A3D);
  static const Color onAccent = Color(0xFF1A0A04);
  static const Color ok = Color(0xFF4CC38A);
}

class AppTheme {
  const AppTheme._();

  static const _display = 'BarlowCondensed';

  static ThemeData light() => _build(
    ColorScheme.fromSeed(
      seedColor: AppPalette.accent,
      brightness: Brightness.light,
      surface: const Color(0xFFF6F7F9),
    ),
  );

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
      tertiary: AppPalette.ok,
      onSurfaceVariant: AppPalette.mute,
      outline: AppPalette.mute,
      outlineVariant: AppPalette.cardRaised,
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: AppPalette.accent.withValues(alpha: 0.2),
      ),
    );
  }
}
