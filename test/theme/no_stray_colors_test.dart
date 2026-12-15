import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every color must come from AppPalette or the theme; raw colors are only
/// allowed in the palette file and the body map painter.
const _exempt = {
  'lib/theme/app_theme.dart',
  'lib/theme/app_look.dart',
  'lib/widgets/body_map.dart',
};
final _stray = RegExp(r'Color\(0x|Colors\.(?!transparent\b)\w+');

void main() {
  test('nothing outside lib/theme uses the old AppPalette or AppTheme.mono', () {
    final hits = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.startsWith('lib/theme/')) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (RegExp(r'AppPalette|AppTheme\.mono').hasMatch(lines[i])) {
          hits.add('${f.path}:${i + 1}');
        }
      }
    }
    expect(hits, isEmpty, reason: hits.join('\n'));
  });

  test('no raw Color(0x...) or Colors.* outside the palette', () {
    final hits = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (_exempt.contains(f.path)) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (_stray.hasMatch(lines[i])) {
          hits.add('${f.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(hits, isEmpty, reason: 'Stray colors:\n${hits.join('\n')}');
  });
}
