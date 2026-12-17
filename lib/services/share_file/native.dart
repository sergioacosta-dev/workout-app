import 'dart:typed_data';

/// Only the web build shares this way; elsewhere the save dialog is used.
Future<bool?> shareFile(String name, Uint8List bytes) async => null;
