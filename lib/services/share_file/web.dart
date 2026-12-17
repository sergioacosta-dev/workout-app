import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

/// The phone's share sheet, where it takes this file: on an iPhone home screen
/// app a plain download is unreliable. Null when it cannot be used, false when
/// the user closed it.
Future<bool?> shareFile(String name, Uint8List bytes) async {
  try {
    final data = web.ShareData(
      files: [
        web.File(
          [bytes.toJS].toJS,
          name,
          web.FilePropertyBag(type: 'application/json'),
        ),
      ].toJS,
    );
    if (!web.window.navigator.canShare(data)) return null;
    await web.window.navigator.share(data).toDart;
    return true;
  } catch (e) {
    if (e.toString().contains('AbortError')) return false;
    debugPrint('Sharing the backup failed, downloading instead: $e');
    return null;
  }
}
