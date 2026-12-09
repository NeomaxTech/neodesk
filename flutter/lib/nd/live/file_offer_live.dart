import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart' hide Dialog;
import 'package:flutter_hbb/desktop/widgets/tabbar_widget.dart' show DesktopTabController;
import 'package:flutter_hbb/models/state_model.dart' show stateGlobal;
import 'package:get/get.dart';
import 'package:flutter_hbb/models/file_model.dart';
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/utils/android_documents.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../features.dart';
import '../l10n.dart';
import '../pages/file_offer.dart';
import 'live_common.dart';
import 'mobile_files_live.dart' show ndFileSize, ndFilesDirKey, ndFilesDirNameKey;

class _Offer {
  _Offer(Map<String, dynamic> evt)
      : id = int.tryParse('${evt['id']}') ?? 0,
        name = '${evt['name'] ?? ''}',
        path = '${evt['path'] ?? ''}',
        size = int.tryParse('${evt['size']}') ?? 0;

  final int id;
  final String name;
  final String path;
  final int size;
}

/// Listens for files the client offers during the session [id] and shows the
/// technician's card for each, one at a time.
class NdFileOfferListener extends StatefulWidget {
  const NdFileOfferListener({super.key, required this.id, required this.ffi, required this.child});

  final String id;
  final FFI ffi;
  final Widget child;

  @override
  State<NdFileOfferListener> createState() => _NdFileOfferListenerState();
}

class _NdFileOfferListenerState extends State<NdFileOfferListener> {
  final _waiting = <_Offer>[];
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    NdHooks.fileOffer[widget.id] = _onOffer;
  }

  @override
  void dispose() {
    if (NdHooks.fileOffer[widget.id] == _onOffer) NdHooks.fileOffer.remove(widget.id);
    super.dispose();
  }

  void _onOffer(Map<String, dynamic> evt) {
    final offer = _Offer(evt);
    if (offer.path.isEmpty || offer.name.isEmpty) return;
    _waiting.add(offer);
    if (isDesktop) unawaited(_toFront());
    unawaited(_next());
  }

  /// On a computer the technician may be in another window or tab: bring the
  /// session's window forward and switch to its tab so the card is seen.
  Future<void> _toFront() async {
    try {
      await windowOnTop(stateGlobal.windowId);
      if (Get.isRegistered<DesktopTabController>()) {
        final tabs = Get.find<DesktopTabController>();
        final index = tabs.state.value.tabs.indexWhere((e) => e.key == widget.id);
        if (index >= 0 && tabs.state.value.selected != index) tabs.jumpTo(index);
      }
    } catch (e) {
      debugPrint('nd offer: to front: $e');
    }
  }

  Future<void> _next() async {
    if (_showing || _waiting.isEmpty || !mounted) return;
    _showing = true;
    final offer = _waiting.removeAt(0);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(16),
        child: _OfferDialog(ffi: widget.ffi, peer: widget.id, offer: offer),
      ),
    );
    _showing = false;
    unawaited(_next());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _OfferDialog extends StatefulWidget {
  const _OfferDialog({required this.ffi, required this.peer, required this.offer});
  final FFI ffi;
  final String peer;
  final _Offer offer;

  @override
  State<_OfferDialog> createState() => _OfferDialogState();
}

class _OfferDialogState extends State<_OfferDialog> {
  NdOfferStage _stage = NdOfferStage.ask;
  int? _job;
  String? _dir;
  String? _dirName;
  String _savedName = '';
  bool _answered = false;
  StreamSubscription<dynamic>? _sub;

  FFI get ffi => widget.ffi;
  _Offer get offer => widget.offer;
  JobController get _jobs => ffi.fileModel.jobController;

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    _sub = _jobs.jobTable.listen((_) => _watch());
  }

  @override
  void dispose() {
    _sub?.cancel();
    // Closing without an answer (the session ended) declines the offer.
    if (!_answered) unawaited(bind.sessionCancelJob(sessionId: ffi.sessionId, actId: offer.id));
    super.dispose();
  }

  String _device() {
    final alias = bind.mainGetPeerOptionSync(id: widget.peer, key: 'alias');
    if (alias.isNotEmpty) return alias;
    final host = ffi.ffiModel.pi.hostname;
    return host.isNotEmpty ? host : widget.peer;
  }

  String _person() {
    final user = ffi.ffiModel.pi.username;
    return user.isNotEmpty ? user : _device();
  }

  void _watch() {
    final id = _job;
    if (id == null || !mounted) return;
    final i = _jobs.getJob(id);
    if (i < 0) return;
    final job = _jobs.jobTable[i];
    final stage = switch (job.state) {
      JobState.done => NdOfferStage.done,
      JobState.error => NdOfferStage.failed,
      _ => NdOfferStage.loading,
    };
    if (stage != _stage || stage == NdOfferStage.loading) setState(() => _stage = stage);
  }

  double _progress() {
    final id = _job;
    if (id == null) return 0;
    final i = _jobs.getJob(id);
    if (i < 0) return 0;
    final job = _jobs.jobTable[i];
    final total = job.totalSize > 0 ? job.totalSize : offer.size;
    return total > 0 ? job.finishedSize / total : 0;
  }

  /// The folder downloads go to: the one picked in Files on Android, the
  /// app's Documents on the iPhone, Downloads on a computer.
  Future<bool> _folder() async {
    if (isAndroid) {
      var dir = bind.mainGetLocalOption(key: ndFilesDirKey);
      var name = bind.mainGetLocalOption(key: ndFilesDirNameKey);
      if (dir.isEmpty) {
        final picked = await AndroidDocuments.selectFolder();
        dir = (picked?['path'] as String?) ?? '';
        if (dir.isEmpty) return false;
        name = (picked?['name'] as String?) ?? dir.split('/').last;
        await bind.mainSetLocalOption(key: ndFilesDirKey, value: dir);
        await bind.mainSetLocalOption(key: ndFilesDirNameKey, value: name);
      }
      _dir = dir;
      _dirName = name.isNotEmpty ? name : dir.split('/').last;
      return true;
    }
    final Directory? base =
        isIOS ? await getApplicationDocumentsDirectory() : (await getDownloadsDirectory()) ?? await getApplicationDocumentsDirectory();
    if (base == null) return false;
    _dir = base.path;
    _dirName = isIOS ? 'Neo Desk' : base.path.split(Platform.pathSeparator).where((p) => p.isNotEmpty).last;
    return true;
  }

  /// A name that doesn't overwrite a file already there: "акт (2).xlsx".
  String _freeName(String dir, String name) {
    if (isAndroid) return name;
    final dot = name.lastIndexOf('.');
    final stem = dot > 0 ? name.substring(0, dot) : name;
    final ext = dot > 0 ? name.substring(dot) : '';
    var candidate = name;
    for (var n = 2; n < 100 && File(PathUtil.join(dir, candidate, Platform.isWindows)).existsSync(); n++) {
      candidate = '$stem ($n)$ext';
    }
    return candidate;
  }

  Future<void> _accept() async {
    _answered = true;
    try {
      if (!await _folder()) {
        _answered = false;
        return;
      }
    } catch (e) {
      debugPrint('nd offer: no folder: $e');
      _answered = false;
      return;
    }
    final dir = _dir!;
    _savedName = _freeName(dir, offer.name);
    final entry = Entry()
      ..entryType = 4
      ..name = offer.name
      ..path = offer.path
      ..size = offer.size;
    final job = _jobs.addTransferJob(entry, true);
    setState(() {
      _job = job;
      _stage = NdOfferStage.loading;
    });
    await bind.sessionSendFiles(
      sessionId: ffi.sessionId,
      actId: job,
      path: offer.path,
      to: PathUtil.join(dir, _savedName, isWindows),
      fileNum: 0,
      includeHidden: false,
      isRemote: true,
      isDir: false,
    );
  }

  Future<void> _decline() async {
    _answered = true;
    await bind.sessionCancelJob(sessionId: ffi.sessionId, actId: offer.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _cancel() async {
    final job = _job;
    if (job != null) await _jobs.cancelJob(job);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final mo = NdL.mo;
    return NdFileOfferCard(
      person: _person(),
      fileName: _stage == NdOfferStage.ask ? offer.name : (_savedName.isNotEmpty ? _savedName : offer.name),
      size: ndFileSize(offer.size),
      device: _device(),
      stage: _stage,
      progress: _progress(),
      savedTo: _dirName == null ? null : NdStrings.fill(mo.offerSavedTo, {'folder': _dirName!}),
      onAccept: _accept,
      onDecline: _decline,
      onCancel: _cancel,
      onClose: () => Navigator.of(context).pop(),
      onOpenFolder: isDesktop && _dir != null ? () => launchUrl(Uri.file(_dir!)) : null,
    );
  }
}
