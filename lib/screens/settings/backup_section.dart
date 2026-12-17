import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/backup.dart';
import '../../domain/friendly_date.dart';
import '../../providers/activity_providers.dart';
import '../../providers/assessment_providers.dart';
import '../../providers/database_provider.dart';
import '../../providers/library_providers.dart';
import '../../providers/plan_providers.dart';
import '../../providers/routine_providers.dart';
import '../../providers/stats_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/backup_files.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';
import '../history/history_screen.dart';

const _lastBackupKey = 'lastBackup';

/// Back up to a file, and restore from one.
class BackupSection extends ConsumerStatefulWidget {
  const BackupSection({super.key});

  @override
  ConsumerState<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<BackupSection> {
  DateTime? _lastBackup;
  bool _busy = false;

  /// The file, built ahead of the tap: Safari refuses to open the share sheet
  /// once anything has been awaited. Nothing else on this screen changes the
  /// data, so only the theme makes it stale.
  Uint8List? _ready;

  @override
  void initState() {
    super.initState();
    _loadDate();
    _prepare();
  }

  Future<Uint8List?> _prepare() async {
    try {
      final json = await exportBackup(
        ref.read(databaseProvider),
        theme: ref.read(themeIdProvider).name,
      );
      return _ready = utf8.encode(json);
    } catch (e, st) {
      // Back up tries again and tells the user if it still fails.
      debugPrint('Could not prepare the backup: $e\n$st');
      return _ready = null;
    }
  }

  Future<void> _loadDate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final date = DateTime.tryParse(prefs.getString(_lastBackupKey) ?? '');
      if (mounted) setState(() => _lastBackup = date);
    } catch (e, st) {
      debugPrint('Could not read the last backup date: $e\n$st');
    }
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// One action at a time, and every failure reaches the user.
  Future<void> _run(Future<void> Function() action, String failure) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on BackupException catch (e) {
      debugPrint('$failure ${e.message}');
      _say(e.message);
    } catch (e, st) {
      debugPrint('$failure $e\n$st');
      _say(failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _backUp() => _run(() async {
    final now = DateTime.now();
    final bytes = _ready ?? await _prepare();
    if (bytes == null) throw StateError('nothing to save');
    final day = now.toIso8601String().substring(0, 10);
    final saved = await ref
        .read(backupFilesProvider)
        .save('workout-backup-$day.json', bytes);
    if (!saved) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastBackupKey, now.toIso8601String());
    if (mounted) setState(() => _lastBackup = now);
  }, 'Could not save the backup.');

  Future<void> _restore() => _run(() async {
    final bytes = await ref.read(backupFilesProvider).pick();
    if (bytes == null || !mounted) return;
    final db = ref.read(databaseProvider);
    // allowMalformed: a photo should be refused as "not a backup", not crash.
    final backup = parseBackup(db, utf8.decode(bytes, allowMalformed: true));
    if (!await _confirm(backup)) return;
    await restoreBackup(db, backup);
    if (!mounted) return;
    final theme = backup.theme;
    if (theme != null) {
      await ref.read(themeIdProvider.notifier).set(AppThemeId.fromName(theme));
    }
    // These read the database once; streams update by themselves.
    for (final provider in [
      assessmentStateProvider,
      statsProvider,
      activePlanProvider,
      libraryExercisesProvider,
      weekActivityProvider,
      lastWorkoutProvider,
      myRoutinesProvider,
      historySessionsProvider,
    ]) {
      ref.invalidate(provider);
    }
    if (!mounted) return;
    _say('Backup restored.');
    context.go('/');
  }, 'Could not read that file.');

  Future<bool> _confirm(Backup backup) async {
    final saved = backup.savedAt;
    final count = backup.finishedWorkouts;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace everything?'),
        content: Text(
          'This file has $count finished ${count == 1 ? 'workout' : 'workouts'}'
          '${saved == null ? '' : ', saved ${friendlyDate(saved, DateTime.now())}'}. '
          'It replaces all the workouts, plans, places and settings on this '
          'device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Replace'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(themeIdProvider, (_, _) {
      _ready = null;
      _prepare();
    });
    final look = context.look;
    final text = Theme.of(context).textTheme;
    final small = text.bodySmall?.copyWith(color: look.mute);

    Widget button(String label, IconData icon, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CyberPanel(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(child: Text(label, style: text.titleMedium)),
            Icon(icon, color: look.mute),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          look.label('Your data'),
          style: small?.copyWith(
            fontFamily: look.labelFont,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        button('Back up to a file', Icons.save_alt, _backUp),
        button('Restore from a file', Icons.upload_file, _restore),
        Text(
          'Your workouts are only on this device. The file is not encrypted.',
          style: small,
        ),
        if (_lastBackup case final date?)
          Text(
            'Last backup: ${friendlyDate(date, DateTime.now())}',
            style: small,
          ),
      ],
    );
  }
}
