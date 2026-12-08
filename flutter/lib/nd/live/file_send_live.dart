import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/file_model.dart' show PathUtil;
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/utils/android_documents.dart';

import '../features.dart';
import '../l10n.dart';
import '../pages/file_offer.dart';

class _Sent {
  _Sent(this.conn, this.name, this.path);
  final int conn;
  final String name;
  final String path;
  int? offer;
  int? job;
  NdSendStage stage = NdSendStage.waiting;
  double progress = 0;
}

/// Files the client sends to the technician: picks one, offers it through
/// the connection and follows what the technician does with it.
class NdFileSend extends ChangeNotifier {
  NdFileSend._() {
    NdHooks.cmFileLog = _onLog;
  }

  static final NdFileSend I = NdFileSend._();

  final _sent = <int, _Sent>{};
  bool _picking = false;

  NdOutgoingFile? of(int conn) {
    final s = _sent[conn];
    if (s == null) return null;
    return NdOutgoingFile(name: s.name, stage: s.stage, progress: s.progress);
  }

  void hide(int conn) {
    if (_sent.remove(conn) != null) notifyListeners();
  }

  Future<String> _staging() async => PathUtil.join(await AndroidDocuments.workspace(), 'nd-offer', false);

  /// The computer offers the file where it lies; nothing is copied.
  Future<void> pickDesktop(int conn) async {
    if (_picking || !isWindows) return;
    _picking = true;
    try {
      final picked = await FilePicker.platform.pickFiles();
      final path = picked?.files.single.path;
      if (path == null) return;
      final name = path.replaceAll('\\', '/').split('/').last;
      _sent[conn] = _Sent(conn, name, path);
      notifyListeners();
      await bind.cmNdOfferFile(connId: conn, path: path);
    } catch (e) {
      debugPrint('nd send: $e');
      showToast(NdL.mo.sendFailed);
    } finally {
      _picking = false;
    }
  }

  Future<void> pick(int conn) async {
    if (_picking || !isAndroid) return;
    _picking = true;
    try {
      List<dynamic>? picked;
      gFFI.ffiModel.beginAndroidDocumentPicker();
      try {
        picked = await gFFI.invokeMethodWithResult<List<dynamic>>(AndroidChannel.kPickImportFiles);
      } finally {
        gFFI.ffiModel.endAndroidDocumentPicker();
      }
      if (picked == null || picked.isEmpty) return;
      final map = picked.first as Map<dynamic, dynamic>;
      final uri = map['uri'] as String?;
      final name = (map['name'] as String?)?.replaceAll('\\', '/').split('/').last;
      if (uri == null || name == null || !PathUtil.validName(name, false)) {
        showToast(NdL.mo.sendFailed);
        return;
      }
      final staging = await _staging();
      await Directory(staging).create(recursive: true);
      final path = PathUtil.join(staging, name, false);
      final ok = await gFFI.invokeMethod(AndroidChannel.kImportFile, {'uri': uri, 'path': path, 'overwrite': true});
      if (ok != true) {
        showToast(NdL.mo.sendFailed);
        return;
      }
      _sent[conn] = _Sent(conn, name, path);
      notifyListeners();
      await bind.cmNdOfferFile(connId: conn, path: path);
    } catch (e) {
      debugPrint('nd send: $e');
      showToast(NdL.mo.sendFailed);
    } finally {
      _picking = false;
    }
  }

  void _onLog(Map<String, dynamic> evt) {
    try {
      if (evt['nd_offer'] != null) {
        _onOffer(jsonDecode(evt['nd_offer'] as String) as Map<String, dynamic>);
      } else if (evt['transfer'] != null) {
        final d = jsonDecode(evt['transfer'] as String);
        for (final j in d is List ? d : [d]) {
          _onTransfer(j as Map<String, dynamic>);
        }
      }
    } catch (e) {
      debugPrint('nd send log: $e');
    }
  }

  void _onOffer(Map<String, dynamic> o) {
    final s = _sent[o['conn'] as int? ?? -1];
    if (s == null) return;
    final state = o['state'];
    // The end of the job comes by job id (Windows reads in the connection manager).
    if (state == 'done' || state == 'failed') {
      if (s.job == null || s.job != o['job'] || s.stage != NdSendStage.running) return;
      s.stage = state == 'done' ? NdSendStage.done : NdSendStage.failed;
      if (state == 'done') s.progress = 1;
      notifyListeners();
      return;
    }
    if (s.path != o['path']) return;
    switch (state) {
      case 'offered':
        s.offer = o['id'] as int?;
      case 'accepted':
        s.job = o['job'] as int?;
        s.stage = NdSendStage.running;
      case 'declined':
        s.stage = NdSendStage.declined;
      case 'error':
        s.stage = NdSendStage.failed;
      default:
        return;
    }
    notifyListeners();
  }

  void _onTransfer(Map<String, dynamic> j) {
    final id = j['id'] as int?;
    if (id == null) return;
    _Sent? s;
    for (final one in _sent.values) {
      if (one.job == id && one.stage == NdSendStage.running) s = one;
    }
    if (s == null) return;
    final total = (j['totalSize'] as num?)?.toDouble() ?? 0;
    final done = (j['finishedSize'] as num?)?.toDouble() ?? 0;
    if (total > 0) s.progress = done / total;
    if (j['done'] == true) {
      s.stage = NdSendStage.done;
      s.progress = 1;
    } else if (j['cancel'] == true || ((j['error'] as String?) ?? '').isNotEmpty) {
      s.stage = NdSendStage.failed;
    }
    notifyListeners();
  }
}
