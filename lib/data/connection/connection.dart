/// The database connection for this platform: a file on phones, browser
/// storage on the web.
library;

export 'native.dart' if (dart.library.js_interop) 'web.dart';
