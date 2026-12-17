import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/backup.dart';
import 'share_file/native.dart'
    if (dart.library.js_interop) 'share_file/web.dart';

/// Getting a backup file out of the app and back in.
abstract class BackupFiles {
  /// False when the user cancelled. A browser download cannot be cancelled
  /// from here, so it counts as saved.
  Future<bool> save(String name, Uint8List bytes);

  /// Null when the user cancelled.
  Future<Uint8List?> pick();
}

class _DeviceBackupFiles implements BackupFiles {
  @override
  Future<bool> save(String name, Uint8List bytes) async {
    final shared = await shareFile(name, bytes);
    if (shared != null) return shared;
    final where = await FilePicker.saveFile(
      fileName: name,
      bytes: bytes,
      mimeType: 'application/json',
    );
    return kIsWeb || where != null;
  }

  @override
  Future<Uint8List?> pick() async {
    // Any type: a filter for .json greys the file out on some phones.
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    if ((await file.length() ?? 0) > kMaxBackupBytes) {
      throw const BackupException('That file is not a backup from this app.');
    }
    return file.readAsBytes();
  }
}

final backupFilesProvider = Provider<BackupFiles>((_) => _DeviceBackupFiles());
