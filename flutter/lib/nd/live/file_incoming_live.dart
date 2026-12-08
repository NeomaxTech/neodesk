import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/main.dart' show showCmWindow;
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:url_launcher/url_launcher.dart';

import '../features.dart';
import '../l10n.dart';
import '../pages/file_incoming.dart';
import 'mobile_files_live.dart' show ndFileSize;

class _In {
  _In({
    required this.conn,
    required this.id,
    required this.name,
    required this.first,
    required this.count,
    required this.size,
    required this.path,
  });
  final int conn;
  final int id;
  final String name;
  final String first;
  final int count;
  final int size;
  final String path;
  NdIncomingStage stage = NdIncomingStage.ask;
  double done = 0;
}

/// Files the technician sends to the phone. The connection holds each one
/// until the user accepts it here.
class NdFileIncoming extends ChangeNotifier {
  NdFileIncoming._() {
    NdHooks.cmIncomingLog = _onLog;
  }

  static final NdFileIncoming I = NdFileIncoming._();

  final _items = <_In>[];
  bool _open = false;

  _In? get _current => _items.isEmpty ? null : _items.first;

  void _onLog(Map<String, dynamic> evt) {
    try {
      if (evt['nd_incoming'] != null) {
        _onState(jsonDecode(evt['nd_incoming'] as String) as Map<String, dynamic>);
      } else if (evt['transfer'] != null) {
        final d = jsonDecode(evt['transfer'] as String);
        for (final j in d is List ? d : [d]) {
          _onTransfer(j as Map<String, dynamic>);
        }
      }
    } catch (e) {
      debugPrint('nd incoming log: $e');
    }
  }

  _In? _find(int? conn, int? id) {
    for (final one in _items) {
      if (one.conn == conn && one.id == id) return one;
    }
    return null;
  }

  void _onState(Map<String, dynamic> o) {
    final conn = o['conn'] as int?;
    final id = o['id'] as int?;
    if (conn == null || id == null) return;
    if (o['state'] == 'asked') {
      if (_find(conn, id) != null) return;
      _items.add(_In(
        conn: conn,
        id: id,
        name: (o['name'] as String?) ?? '',
        first: (o['first'] as String?) ?? '',
        count: (o['count'] as num?)?.toInt() ?? 1,
        size: (o['size'] as num?)?.toInt() ?? 0,
        path: (o['path'] as String?) ?? '',
      ));
      notifyListeners();
      _show();
      return;
    }
    final one = _find(conn, id);
    if (one == null) return;
    switch (o['state']) {
      case 'canceled':
        if (one.stage == NdIncomingStage.ask) one.stage = NdIncomingStage.gone;
      case 'error':
        one.stage = NdIncomingStage.failed;
      default:
        return;
    }
    notifyListeners();
  }

  void _onTransfer(Map<String, dynamic> j) {
    final id = j['id'] as int?;
    _In? one;
    for (final x in _items) {
      if (x.id == id && x.stage == NdIncomingStage.loading) one = x;
    }
    if (one == null) return;
    one.done = (j['finishedSize'] as num?)?.toDouble() ?? one.done;
    if (j['done'] == true) {
      one.stage = NdIncomingStage.done;
      one.done = one.size.toDouble();
    } else if (j['cancel'] == true) {
      if (one.stage == NdIncomingStage.loading) one.stage = NdIncomingStage.gone;
    } else if (((j['error'] as String?) ?? '').isNotEmpty) {
      one.stage = NdIncomingStage.failed;
    }
    notifyListeners();
  }

  void _answer(_In one, bool accept) {
    bind.cmNdIncomingAnswer(connId: one.conn, id: one.id, accept: accept);
  }

  void accept() {
    final one = _current;
    if (one == null || one.stage != NdIncomingStage.ask) return;
    one.stage = NdIncomingStage.loading;
    _answer(one, true);
    notifyListeners();
  }

  void decline() {
    final one = _current;
    if (one == null || one.stage != NdIncomingStage.ask) return;
    one.stage = NdIncomingStage.declined;
    _answer(one, false);
    notifyListeners();
  }

  void cancel() {
    final one = _current;
    if (one == null || one.stage != NdIncomingStage.loading) return;
    one.stage = NdIncomingStage.cancelled;
    _answer(one, false);
    notifyListeners();
  }

  /// The received file in an app the user has for it. Apps are not
  /// installed from here: the user does that in Files.
  Future<void> open() async {
    final one = _current;
    if (one == null || !_canOpen(one)) return;
    if (isDesktop) {
      if (!await launchUrl(Uri.file(one.path))) showToast(NdL.mo.inOpenFailed);
      return;
    }
    final path = '${one.path.replaceAll(RegExp(r'/+$'), '')}/${one.first.replaceAll('\\', '/')}';
    try {
      final ok = await gFFI.invokeMethodWithResult<bool>('nd_open_file', {'path': path});
      if (ok == false) showToast(NdL.mo.inOpenNone);
    } catch (e) {
      debugPrint('nd open file: $e');
      showToast(NdL.mo.inOpenFailed);
    }
  }

  /// Android opens one received file in an app; a computer opens the folder.
  static bool _canOpen(_In one) =>
      one.stage == NdIncomingStage.done &&
      (isDesktop ? one.path.isNotEmpty : isAndroid && one.count == 1 && one.first.isNotEmpty && !ndIsAppFile(one.name));

  /// Leaves the result screen; the next file waiting, if any, comes up.
  void close() {
    final one = _current;
    if (one == null) return;
    if (one.stage == NdIncomingStage.ask) {
      decline();
      return;
    }
    if (one.stage == NdIncomingStage.loading) return;
    _items.removeAt(0);
    notifyListeners();
  }

  void _show() {
    if (isDesktop && !gFFI.serverModel.hideCm) showCmWindow();
    final nav = globalKey.currentState;
    if (_open || nav == null) return;
    _open = true;
    nav
        .push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => const _IncomingPage()))
        .whenComplete(() => _open = false);
  }
}

class _IncomingPage extends StatefulWidget {
  const _IncomingPage();

  @override
  State<_IncomingPage> createState() => _IncomingPageState();
}

class _IncomingPageState extends State<_IncomingPage> {
  final m = NdFileIncoming.I;

  @override
  void initState() {
    super.initState();
    m.addListener(_changed);
    gFFI.serverModel.addListener(_changed);
  }

  @override
  void dispose() {
    m.removeListener(_changed);
    gFFI.serverModel.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    if (m._current == null) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {});
  }

  String? _person(int conn) {
    for (final c in gFFI.serverModel.clients) {
      if (c.id == conn && !c.disconnected) return c.name.isEmpty ? c.peerId : c.name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final one = m._current;
    if (one == null) return const SizedBox.shrink();
    final person = _person(one.conn);
    if (person == null && one.stage == NdIncomingStage.ask) one.stage = NdIncomingStage.gone;
    final parts = one.path.replaceAll('\\', '/').split('/').where((s) => s.isNotEmpty).toList();
    final folder = parts.isEmpty ? one.path : parts.last;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) m.close();
      },
      child: NdIncomingFileView(
        person: person ?? '',
        name: one.name,
        count: one.count,
        size: ndFileSize(one.size),
        folder: folder,
        stage: one.stage,
        progress: one.size > 0 ? one.done / one.size : 0,
        progressText: one.size > 0
            ? NdStrings.fill(NdL.mo.inProgress, {'done': ndFileSize(one.done), 'total': ndFileSize(one.size)})
            : '',
        onAccept: m.accept,
        onDecline: m.decline,
        onCancel: m.cancel,
        onClose: m.close,
        onOpen: NdFileIncoming._canOpen(one) ? m.open : null,
        openLabel: isDesktop ? NdL.mo.offerOpenFolder : null,
        desktop: isDesktop,
      ),
    );
  }
}
