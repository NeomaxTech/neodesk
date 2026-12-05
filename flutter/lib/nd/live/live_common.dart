import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';

import '../l10n.dart';
import '../pages/main_screen.dart' show NdServerState;

/// Live adapters read the client's models (gFFI, bind) and feed the pure
/// NeoDesk views. Everything that touches upstream lives under lib/nd/live.

/// Our strings follow the app's language option. Each window is its own
/// Flutter engine, so every live entry point calls this.
void ndInitLocale() {
  NdL.resolver ??= () {
    try {
      return bind.mainGetLocalOption(key: kCommConfKeyLang);
    } catch (_) {
      return '';
    }
  };
}

/// Server status as the nav rail and settings show it. Reads the same state
/// upstream's OnlineStatusWidget keeps fresh (it stays mounted, offstage).
NdServerState ndServerState() {
  final stopped =
      Get.isRegistered<RxBool>(tag: 'stop-service') && Get.find<RxBool>(tag: 'stop-service').value;
  if (stopped) return NdServerState.serviceStopped;
  return switch (stateGlobal.svcStatus.value) {
    SvcStatus.ready => NdServerState.online,
    SvcStatus.connecting => NdServerState.connecting,
    SvcStatus.notReady => NdServerState.offline,
  };
}

/// HH:mm for the event log.
String ndClock(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
