import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import 'pages/showcase_page.dart';

/// The component showcase opens instead of the app when the client starts with
/// the environment variable NEODESK_SHOWCASE=1 (desktop only).
bool ndShowcaseRequested() {
  if (kIsWeb) return false;
  if (!(Platform.isWindows || Platform.isMacOS || Platform.isLinux)) return false;
  return Platform.environment['NEODESK_SHOWCASE'] == '1';
}

Future<void> runNdShowcase(ThemeData light, ThemeData dark) async {
  await windowManager.ensureInitialized();
  await windowManager.waitUntilReadyToShow(
    const WindowOptions(size: Size(1440, 900), center: true, title: 'NeoDesk — компоненты'),
    () async {
      await windowManager.show();
      await windowManager.focus();
    },
  );
  runApp(NdShowcaseApp(light: light, dark: dark));
}
