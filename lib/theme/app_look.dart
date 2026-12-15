import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The themes a person can pick. [name] is what is saved.
enum AppThemeId {
  hazard('Hazard', 'Dark and amber'),
  blush('Blush', 'Soft and light'),
  minimal('Minimal', 'Black and white');

  const AppThemeId(this.label, this.subtitle);

  final String label;
  final String subtitle;

  /// A saved name back to a theme; anything unknown is [hazard].
  static AppThemeId fromName(String? name) => values.firstWhere(
    (t) => t.name == name,
    orElse: () => hazard,
  );
}

/// How a panel is drawn.
enum PanelStyle {
  /// Filled, 1px line, a 3px accent rule down the left edge.
  accentEdge,

  /// Filled, rounded, 1px line and a soft shadow.
  soft,

  /// No fill: one line across the top.
  ruled,
}

/// Everything a theme decides: colours, fonts and shapes. Read it with
/// `context.look`.
@immutable
class AppLook extends ThemeExtension<AppLook> {
  const AppLook({
    required this.ink,
    required this.card,
    required this.cardRaised,
    required this.line,
    required this.accent,
    required this.secondary,
    required this.warn,
    required this.text,
    required this.mute,
    required this.onAccent,
    required this.ok,
    required this.brightness,
    required this.bodyFont,
    required this.labelFont,
    required this.buttonRadius,
    required this.panelRadius,
    required this.chipRadius,
    required this.panelStyle,
    this.shadows = const [],
    this.labelsUppercase = false,
  });

  final Color ink; // background
  final Color card; // panel
  final Color cardRaised;
  final Color line;
  final Color accent;
  final Color secondary;
  final Color warn;
  final Color text;
  final Color mute;
  final Color onAccent;
  final Color ok;
  final Brightness brightness;
  final String bodyFont;
  final String labelFont;
  final double buttonRadius;
  final double panelRadius;
  final double chipRadius;
  final PanelStyle panelStyle;
  final List<BoxShadow> shadows;
  final bool labelsUppercase;

  /// Today's look (the Hazard Amber palette).
  static const hazard = AppLook(
    ink: Color(0xFF100C08),
    card: Color(0xFF1C150D),
    cardRaised: Color(0xFF2A2013),
    line: Color(0xFF5A4020),
    accent: Color(0xFFFFB000),
    secondary: Color(0xFFFF6A3D),
    warn: Color(0xFFFF3355),
    text: Color(0xFFFFEACB),
    mute: Color(0xFFB39A73),
    onAccent: Color(0xFF1A0F00),
    ok: Color(0xFF4CC38A),
    brightness: Brightness.dark,
    bodyFont: 'HomeVideo',
    labelFont: 'HomeVideo',
    buttonRadius: 4,
    panelRadius: 4,
    chipRadius: 0,
    panelStyle: PanelStyle.accentEdge,
  );

  static const blush = AppLook(
    ink: Color(0xFFFFF4F6),
    card: Color(0xFFFFFFFF),
    cardRaised: Color(0xFFFBE8EE),
    line: Color(0xFFF1D3DC),
    accent: Color(0xFFB84870),
    secondary: Color(0xFF7A5FB5),
    warn: Color(0xFFC62840),
    text: Color(0xFF4B3140),
    mute: Color(0xFF7A6070),
    onAccent: Color(0xFFFFFFFF),
    ok: Color(0xFF2E7D5B),
    brightness: Brightness.light,
    bodyFont: 'Barlow',
    labelFont: 'Barlow',
    buttonRadius: 999,
    panelRadius: 20,
    chipRadius: 999,
    panelStyle: PanelStyle.soft,
    shadows: [
      BoxShadow(color: Color(0x21B84870), blurRadius: 18, offset: Offset(0, 6)),
    ],
  );

  static const minimal = AppLook(
    ink: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    cardRaised: Color(0xFFF4F4F4),
    line: Color(0xFFE0E0E0),
    accent: Color(0xFF111111),
    secondary: Color(0xFF444444),
    warn: Color(0xFFB3261E),
    text: Color(0xFF111111),
    mute: Color(0xFF6E6E6E),
    onAccent: Color(0xFFFFFFFF),
    ok: Color(0xFF1E7B4F),
    brightness: Brightness.light,
    bodyFont: 'IBMPlexSans',
    labelFont: 'IBMPlexSans',
    buttonRadius: 0,
    panelRadius: 0,
    chipRadius: 0,
    panelStyle: PanelStyle.ruled,
    labelsUppercase: true,
  );

  static AppLook of(AppThemeId id) => switch (id) {
    AppThemeId.hazard => hazard,
    AppThemeId.blush => blush,
    AppThemeId.minimal => minimal,
  };

  /// A line that has to stay visible (body map, empty-state rules): the plain
  /// `line` is too faint on the light themes.
  Color get outline => brightness == Brightness.dark ? line : mute;

  /// Status and navigation bar icons that read on this theme's background.
  SystemUiOverlayStyle get overlayStyle {
    final icons = brightness == Brightness.dark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: brightness,
      systemNavigationBarColor: ink,
      systemNavigationBarIconBrightness: icons,
    );
  }

  /// A small section label, upper-cased where the theme asks for it.
  String label(String s) => labelsUppercase ? s.toUpperCase() : s;

  @override
  AppLook copyWith({Color? accent}) => AppLook(
    ink: ink,
    card: card,
    cardRaised: cardRaised,
    line: line,
    accent: accent ?? this.accent,
    secondary: secondary,
    warn: warn,
    text: text,
    mute: mute,
    onAccent: onAccent,
    ok: ok,
    brightness: brightness,
    bodyFont: bodyFont,
    labelFont: labelFont,
    buttonRadius: buttonRadius,
    panelRadius: panelRadius,
    chipRadius: chipRadius,
    panelStyle: panelStyle,
    shadows: shadows,
    labelsUppercase: labelsUppercase,
  );

  /// Themes switch at once; there is nothing to blend.
  @override
  AppLook lerp(ThemeExtension<AppLook>? other, double t) =>
      other is AppLook && t >= 0.5 ? other : this;
}

extension LookContext on BuildContext {
  /// The current theme's look; a plain `MaterialApp` without one gets Hazard.
  AppLook get look => Theme.of(this).extension<AppLook>() ?? AppLook.hazard;
}
