import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:path_provider/path_provider.dart';

/// NeoDesk: the last picture of a remote screen, kept small on this computer and shown
/// on that device's card in "Recent devices". It is saved when a session closes.
class NdPeerThumbs {
  static const double _width = 480;
  static String? _dir;
  static final Map<String, (DateTime, Uint8List)> _cache = {};

  /// Finds the folder once; cards show pictures after this completes.
  static Future<void> init() async {
    if (_dir != null) return;
    try {
      final base = await getApplicationSupportDirectory();
      final d = Directory('${base.path}${Platform.pathSeparator}nd-thumbs');
      if (!await d.exists()) await d.create(recursive: true);
      _dir = d.path;
    } catch (_) {}
  }

  static String _file(String dir, String id) =>
      '$dir${Platform.pathSeparator}${id.replaceAll(RegExp(r'[^0-9A-Za-z_-]'), '_')}.png';

  /// Saves [image] scaled to 480 px wide. Never throws: a missing picture only means
  /// the card shows a device icon.
  static Future<void> save(String id, ui.Image? image) async {
    if (id.isEmpty || image == null || image.width == 0 || image.height == 0) return;
    try {
      await init();
      final dir = _dir;
      if (dir == null) return;
      final w = _width.round();
      final h = (image.height * _width / image.width).round();
      final rec = ui.PictureRecorder();
      ui.Canvas(rec).drawImageRect(
        image,
        ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
        ui.Paint()..filterQuality = ui.FilterQuality.medium,
      );
      final small = await rec.endRecording().toImage(w, h);
      final data = await small.toByteData(format: ui.ImageByteFormat.png);
      small.dispose();
      if (data == null) return;
      await File(_file(dir, id)).writeAsBytes(data.buffer.asUint8List(), flush: true);
    } catch (_) {}
  }

  /// The saved picture of [id], or null. Read from disk only when the file changed.
  static Uint8List? of(String id) {
    final dir = _dir;
    if (dir == null || id.isEmpty) return null;
    try {
      final f = File(_file(dir, id));
      if (!f.existsSync()) return null;
      final changed = f.lastModifiedSync();
      final hit = _cache[id];
      if (hit != null && hit.$1 == changed) return hit.$2;
      final bytes = f.readAsBytesSync();
      _cache[id] = (changed, bytes);
      return bytes;
    } catch (_) {
      return null;
    }
  }
}
