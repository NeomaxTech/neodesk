import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/shared_state.dart';
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:get/get.dart';

import '../l10n.dart';
import '../models/history_store.dart';
import '../pages/history_screen.dart';
import '../widgets/widgets.dart';
import 'first_run_live.dart' show ndBuildOrg;
import 'live_common.dart';

/// Records one of the technician's sessions (remote screen or file transfer)
/// from the moment the peer answers until its tab closes.
class NdOutgoingHistory {
  NdOutgoingHistory(this.ffi, this.id, {this.files = false}) {
    _worker = ever(ffi.ffiModel.pi.isSet, (bool set) {
      if (set) _begin();
    });
    if (ffi.ffiModel.pi.isSet.value) _begin();
  }

  final FFI ffi;
  final String id;
  final bool files;
  Worker? _worker;
  NdHistWriter? _writer;
  bool _starting = false;
  bool _closed = false;
  bool? _viewOnly;
  bool _controlled = false;

  String _name() {
    final alias = bind.mainGetPeerOptionSync(id: id, key: 'alias');
    if (alias.isNotEmpty) return alias;
    final host = ffi.ffiModel.pi.hostname;
    return host.isNotEmpty ? host : ndFormatId(id);
  }

  String? _who() {
    final user = ffi.ffiModel.pi.username;
    return user.isEmpty ? null : user;
  }

  bool? _direct() {
    final tag = ConnectionTypeState.tag(id);
    if (!Get.isRegistered<ConnectionType>(tag: tag)) return null;
    final v = ConnectionTypeState.find(id).direct.value;
    if (v == ConnectionType.strDirect) return true;
    if (v == ConnectionType.strIndirect) return false;
    return null;
  }

  Future<void> _begin() async {
    if (_writer != null || _starting || _closed) return;
    _starting = true;
    ndInitLocale();
    try {
      final open = await NdHistoryStore.findOpen(id, NdHistDir.outgoing);
      if (_closed) return;
      final viewOnly = !files && ffi.ffiModel.viewOnly;
      final r = open ??
          NdHistRecord(
            key: NdHistoryStore.newKey(NdHistDir.outgoing, id),
            dir: NdHistDir.outgoing,
            start: DateTime.now(),
            peerId: id,
            device: _name(),
            kind: files
                ? NdHistKind.files
                : viewOnly
                    ? NdHistKind.viewOnly
                    : NdHistKind.control,
          );
      r.who ??= _who();
      r.direct = _direct() ?? r.direct;
      if (open == null) {
        r.log(NdL.h.histEvConnected);
        if (viewOnly) r.log(NdL.h.histEvViewOnly);
      }
      _viewOnly = viewOnly;
      _controlled = r.kind == NdHistKind.control;
      _writer = NdHistWriter(r);
      await _writer!.save();
      if (!files) ffi.ffiModel.addListener(_onModel);
    } catch (e) {
      debugPrint('nd history: $e');
    } finally {
      _starting = false;
    }
  }

  void _onModel() {
    final w = _writer;
    if (w == null || !w.open) return;
    final r = w.record;
    var changed = false;
    final direct = _direct();
    if (direct != null && direct != r.direct) {
      r.direct = direct;
      changed = true;
    }
    final viewOnly = ffi.ffiModel.viewOnly;
    if (viewOnly != _viewOnly) {
      _viewOnly = viewOnly;
      r.log(viewOnly ? NdL.h.histEvViewOnly : NdL.h.histEvControl);
      if (!viewOnly && !_controlled) {
        _controlled = true;
        r.kind = NdHistKind.control;
      }
      changed = true;
    }
    if (changed) w.save();
  }

  /// [closeSession] false: the tab moved to another window, which goes on
  /// with the same record.
  void dispose({bool closeSession = true}) {
    _closed = true;
    _worker?.dispose();
    if (!files) ffi.ffiModel.removeListener(_onModel);
    final w = _writer;
    if (w == null) return;
    w.record.direct = _direct() ?? w.record.direct;
    if (closeSession) {
      w.finish(text: NdL.h.histEvEnded);
    } else {
      w.detach();
    }
  }
}

/// Records one connection to this computer in the connection-manager
/// window: who, what was allowed, what changed, how it ended.
class NdIncomingHistory {
  NdIncomingHistory(this.client);

  final Client client;
  NdHistWriter? _writer;
  bool _done = false;

  NdHistRecord _record() {
    final (NdHistKind, String?) typed = switch (client.type_()) {
      ClientType.remote => (client.keyboard ? NdHistKind.control : NdHistKind.viewOnly, null),
      ClientType.file => (NdHistKind.files, null),
      ClientType.camera => (NdHistKind.other, translate('View camera')),
      ClientType.portForward => (NdHistKind.other, translate('TCP tunneling')),
      ClientType.terminal => (NdHistKind.other, translate('Terminal')),
    };
    final (kind, label) = typed;
    return NdHistRecord(
      key: NdHistoryStore.newKey(NdHistDir.incoming, client.peerId),
      dir: NdHistDir.incoming,
      start: DateTime.now(),
      peerId: client.peerId,
      device: client.name.isEmpty ? ndFormatId(client.peerId) : client.name,
      kind: kind,
      kindLabel: label,
    );
  }

  /// The person allowed the connection; [text] is the first line of the
  /// card's log.
  void started(String text) {
    if (_writer != null || _done) return;
    final r = _record()..log(text);
    _writer = NdHistWriter(r)..save();
  }

  void log(String text) {
    final w = _writer;
    if (w == null || !w.open) return;
    w.record.log(text);
    if (client.type_() == ClientType.remote && client.keyboard) {
      w.record.kind = NdHistKind.control;
    }
    w.save();
  }

  void declined() {
    if (_writer != null || _done) return;
    _done = true;
    final r = _record()
      ..log(NdStrings.fill(NdL.h.histEvRequest, {'name': client.name}))
      ..log(NdL.h.histEvYouDeclined);
    NdHistWriter(r).finish(declined: true);
  }

  void ended() {
    if (_done) return;
    _done = true;
    _writer?.finish(text: NdL.h.histEvEnded);
  }
}

/// The "Session history" section of the main window.
class NdHistoryLive extends StatefulWidget {
  const NdHistoryLive({super.key});

  @override
  State<NdHistoryLive> createState() => _NdHistoryLiveState();
}

class _NdHistoryLiveState extends State<NdHistoryLive> {
  final _query = TextEditingController();
  final _note = TextEditingController();
  List<NdHistSession> _sessions = const [];
  bool _loading = true;
  String? _error;
  late NdHistDir _dir = _showOutgoing ? NdHistDir.outgoing : NdHistDir.incoming;
  NdHistPeriod _period = NdHistPeriod.last7;
  String? _pick;
  String? _noteFor;
  NdNoteState _noteState = NdNoteState.idle;
  StreamSubscription<void>? _changes;
  Timer? _tick;
  final String? _org = ndBuildOrg()?.name;

  bool get _showOutgoing => !bind.isIncomingOnly();
  bool get _showIncoming => !bind.isOutgoingOnly();

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    _load();
    _changes = NdHistoryStore.changes().listen((_) => _load());
    // Durations of running sessions and stale ones.
    _tick = Timer.periodic(const Duration(seconds: 30), (_) => _load());
    _query.addListener(_syncPick);
  }

  @override
  void dispose() {
    _changes?.cancel();
    _tick?.cancel();
    _query.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final now = DateTime.now();
      final lost = NdL.h.histEvLost;
      final records = await NdHistoryStore.loadRecords();
      if (!mounted) return;
      setState(() {
        _sessions = [for (final r in records) r.toSession(now, lostText: lost)];
        _loading = false;
        _error = null;
      });
      _syncPick();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  List<NdHistSession> get _rows =>
      ndFilterHistory(_sessions, dir: _dir, period: _period, now: DateTime.now(), query: _query.text);

  /// Keeps the note field on the session shown in the details panel without
  /// throwing away what is being typed.
  void _syncPick() {
    final rows = _rows;
    NdHistSession? s;
    for (final r in rows) {
      if (r.key == _pick) s = r;
    }
    s ??= rows.isEmpty ? null : rows.first;
    if (s == null || s.key == _noteFor) return;
    _noteFor = s.key;
    _note.text = s.note;
    if (_noteState != NdNoteState.idle) setState(() => _noteState = NdNoteState.idle);
  }

  void _select(String key) {
    setState(() => _pick = key);
    _syncPick();
  }

  Future<void> _saveNote() async {
    final key = _noteFor;
    if (key == null) return;
    setState(() => _noteState = NdNoteState.saving);
    try {
      await NdHistoryStore.saveNote(key, _note.text.trim());
      if (!mounted) return;
      setState(() {
        _noteState = NdNoteState.saved;
        _sessions = [
          for (final s in _sessions)
            s.key == key
                ? NdHistSession(
                    key: s.key,
                    dir: s.dir,
                    start: s.start,
                    end: s.end,
                    live: s.live,
                    peerId: s.peerId,
                    device: s.device,
                    who: s.who,
                    kind: s.kind,
                    kindLabel: s.kindLabel,
                    direct: s.direct,
                    declined: s.declined,
                    note: _note.text.trim(),
                    events: s.events,
                  )
                : s,
        ];
      });
    } catch (_) {
      if (mounted) setState(() => _noteState = NdNoteState.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NdHistoryView(
      sessions: _sessions,
      dir: _dir,
      onDir: (d) {
        setState(() {
          _dir = d;
          _pick = null;
        });
        _syncPick();
      },
      period: _period,
      onPeriod: (p) {
        setState(() => _period = p);
        _syncPick();
      },
      query: _query,
      now: DateTime.now(),
      selected: _pick,
      onSelect: _select,
      note: _note,
      noteState: _noteState,
      onSaveNote: _saveNote,
      onReconnect: _showOutgoing
          ? (s) => connect(context, s.peerId, isFileTransfer: s.kind == NdHistKind.files)
          : null,
      orgName: _org,
      showIncoming: _showIncoming,
      showOutgoing: _showOutgoing,
      loading: _loading,
      error: _error,
    );
  }
}

