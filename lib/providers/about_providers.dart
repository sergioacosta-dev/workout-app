import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a link in another app. Overridable so tests need no platform.
final linkLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (_) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// The app's version name, e.g. `1.0.0`.
final appVersionProvider = FutureProvider<String>(
  (_) async => (await PackageInfo.fromPlatform()).version,
);

/// The build number, which tells releases of one version apart.
final appBuildProvider = FutureProvider<String>(
  (_) async => (await PackageInfo.fromPlatform()).buildNumber,
);
