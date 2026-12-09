import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/platform_model.dart';

const ndSaveCellularKey = 'nd-save-cellular';

/// Off Wi-Fi the phone asks the computer for at most this much video.
const _capKbps = 3000;

bool get ndSaveCellular => bind.mainGetLocalOption(key: ndSaveCellularKey) != 'N';

/// Upstream's base bitrate in kbit/s for a screen size (scrap's base_bitrate);
/// the quality ratio multiplies it.
int ndBaseBitrate(int width, int height) {
  const presets = [
    (640, 480, 400),
    (800, 600, 500),
    (1024, 768, 800),
    (1280, 720, 1000),
    (1366, 768, 1100),
    (1440, 900, 1300),
    (1600, 900, 1500),
    (1920, 1080, 2073),
    (2048, 1080, 2200),
    (2560, 1440, 3000),
    (3440, 1440, 4000),
    (3840, 2160, 5000),
    (7680, 4320, 12000),
  ];
  final pixels = width * height;
  var best = presets[7];
  var diff = -1;
  for (final p in presets) {
    final d = (p.$1 * p.$2 - pixels).abs();
    if (diff < 0 || d < diff) {
      diff = d;
      best = p;
    }
  }
  return (best.$3 * pixels / (best.$1 * best.$2)).round();
}

/// Watches one session on the phone: on a cellular network it lowers the
/// quality the computer sends so the video stays under 3 Mbit/s, and gives the
/// person's own quality back on Wi-Fi. Nothing is saved to the peer's settings.
class NdTrafficSaver {
  NdTrafficSaver(this.ffi);
  final FFI ffi;

  Timer? _timer;
  // What was last asked for, with the person's own quality at the time: when
  // they change it on a cellular network the cap is sent again.
  String? _sent;
  bool _busy = false;

  void start() {
    if (!isAndroid) return;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => unawaited(_tick()));
    unawaited(_tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<double?> _ratio() async {
    final q = await bind.sessionGetImageQuality(sessionId: ffi.sessionId);
    switch (q) {
      case kRemoteImageQualityBest:
        return 1.5;
      case kRemoteImageQualityBalanced:
        return 0.67;
      case kRemoteImageQualityLow:
        return 0.5;
      case kRemoteImageQualityCustom:
        final v = await bind.sessionGetCustomImageQuality(sessionId: ffi.sessionId);
        return v == null || v.isEmpty ? null : v.first / 50;
    }
    return null;
  }

  Future<void> _tick() async {
    if (_busy) return;
    _busy = true;
    try {
      final d = ffi.ffiModel.pi.tryGetDisplay();
      if (d == null || d.width <= 0 || d.height <= 0) return;
      int? want;
      double? ratio;
      if (ndSaveCellular && (await gFFI.invokeMethodWithResult<bool>('nd_network_cellular') ?? false)) {
        final cap = _capKbps / ndBaseBitrate(d.width, d.height);
        ratio = await _ratio();
        if (ratio != null && ratio > cap) want = (cap * 50).floor().clamp(10, 2000);
      }
      final key = want == null ? null : '$want:$ratio';
      if (key == _sent) return;
      if (want != null) {
        await bind.sessionNdCapImageQuality(sessionId: ffi.sessionId, value: want);
      } else {
        await _restore();
      }
      _sent = key;
    } catch (e) {
      debugPrint('nd traffic: $e');
    } finally {
      _busy = false;
    }
  }

  Future<void> _restore() async {
    final q = await bind.sessionGetImageQuality(sessionId: ffi.sessionId);
    if (q == kRemoteImageQualityCustom) {
      final v = await bind.sessionGetCustomImageQuality(sessionId: ffi.sessionId);
      if (v != null && v.isNotEmpty) {
        await bind.sessionSetCustomImageQuality(sessionId: ffi.sessionId, value: v.first);
      }
    } else if (q != null) {
      await bind.sessionSetImageQuality(sessionId: ffi.sessionId, value: q);
    }
  }
}
