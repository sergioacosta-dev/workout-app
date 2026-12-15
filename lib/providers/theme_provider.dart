import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_look.dart';

const _themeKey = 'theme';

/// The saved theme, read before the first frame. Anything missing, unknown or
/// unreadable is Hazard.
Future<AppThemeId> loadSavedTheme() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return AppThemeId.fromName(prefs.getString(_themeKey));
  } catch (e, st) {
    debugPrint('Could not read the saved theme: $e\n$st');
    return AppThemeId.hazard;
  }
}

/// The theme the app starts with; `main()` overrides it with the saved one.
final initialThemeProvider = Provider<AppThemeId>((_) => AppThemeId.hazard);

/// How a pick is stored. Overridable so a test can make it fail.
final themeSaverProvider = Provider<Future<void> Function(AppThemeId)>(
  (_) => (id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, id.name);
  },
);

class ThemeIdNotifier extends Notifier<AppThemeId> {
  @override
  AppThemeId build() => ref.read(initialThemeProvider);

  /// Applies [id] at once, then saves it; a failed save is logged and the
  /// theme still holds for this session.
  Future<void> set(AppThemeId id) async {
    state = id;
    try {
      await ref.read(themeSaverProvider)(id);
    } catch (e, st) {
      debugPrint('Could not save the theme: $e\n$st');
    }
  }
}

final themeIdProvider = NotifierProvider<ThemeIdNotifier, AppThemeId>(
  ThemeIdNotifier.new,
);
