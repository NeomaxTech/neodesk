import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/server_page.dart' show checkClickTime;
import 'package:flutter_hbb/models/chat_model.dart';
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart';

import '../l10n.dart';
import '../pages/connection_screen.dart';
import '../widgets/widgets.dart';
import 'file_incoming_live.dart';
import 'file_send_live.dart';
import 'history_live.dart';
import 'live_common.dart';

const _permNames = {
  NdPerm.control: 'keyboard',
  NdPerm.clipboard: 'clipboard',
  NdPerm.files: 'file',
  NdPerm.restart: 'restart',
  NdPerm.audio: 'audio',
};

/// One connection in the connection-manager window (the person at this
/// computer): the incoming request, the session, the end of it.
class NdClientCardLive extends StatefulWidget {
  const NdClientCardLive({super.key, required this.client});
  final Client client;

  @override
  State<NdClientCardLive> createState() => _NdClientCardLiveState();
}

class _NdClientCardLiveState extends State<NdClientCardLive> {
  Client get client => widget.client;
  final List<NdEvent> _events = [];
  DateTime? _since;
  bool _paused = false;
  bool _wasAuthorized = false;
  late final _history = NdIncomingHistory(client);

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    NdFileIncoming.I;
    NdFileSend.I.addListener(_changed);
    // The tab's header used to announce selection; keep chat and file state
    // pointing at this client.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      gFFI.serverModel.tabController.onSelected?.call(client.id.toString());
    });
  }

  bool get _hasPermissions => client.type_() == ClientType.remote;

  bool get _canModify =>
      bind.mainGetBuildinOption(key: kOptionEnablePermChangeInAcceptWindow) != 'N';

  List<bool> get _values => [
    true,
    client.keyboard,
    client.clipboard,
    client.file,
    client.restart,
    client.audio,
  ];

  void _setLocal(NdPerm p, bool v) {
    switch (p) {
      case NdPerm.control:
        client.keyboard = v;
      case NdPerm.clipboard:
        client.clipboard = v;
      case NdPerm.files:
        client.file = v;
      case NdPerm.restart:
        client.restart = v;
      case NdPerm.audio:
        client.audio = v;
      case NdPerm.screen:
        break;
    }
  }

  void _switch(NdPerm p, bool v, {bool log = true}) {
    final name = _permNames[p];
    if (name == null || !_canModify) return;
    checkClickTime(client.id, () {
      bind.cmSwitchPermission(connId: client.id, name: name, enabled: v);
      if (!mounted) return;
      setState(() {
        _setLocal(p, v);
        if (log && client.authorized) {
          final s = NdL.s;
          _log(NdStrings.fill(v ? s.evPermOn : s.evPermOff, {'perm': ndPermShort(p)}));
        }
      });
    });
  }

  void _log(String text) {
    _events.add(NdEvent(time: ndClock(DateTime.now()), text: text));
    _history.log(text);
  }

  void _noteAuthorized() {
    if (_wasAuthorized || !client.authorized) return;
    _wasAuthorized = true;
    _since = DateTime.now();
    final allowed = <String>[
      for (final p in NdPerm.values)
        if (p == NdPerm.screen || _values[p.index]) ndPermShort(p),
    ];
    _log(
      NdStrings.fill(NdL.s.evConnected, {
        'name': client.name,
        'perms': _hasPermissions ? allowed.join(', ') : (_kindLabel() ?? ''),
      }),
    );
    _history.started(_events.last.text);
  }

  String? _kindLabel() {
    return switch (client.type_()) {
      ClientType.remote => null,
      ClientType.file => NdL.s.fileTransferOnly,
      ClientType.camera => translate('View camera'),
      ClientType.portForward => translate('TCP tunneling'),
      ClientType.terminal => translate('Terminal'),
    };
  }

  void _togglePause() {
    final pause = !_paused;
    setState(() {
      _paused = pause;
      _log(pause ? NdL.s.evPaused : NdL.s.evResumed);
    });
    _switch(NdPerm.control, !pause, log: false);
  }

  Future<void> _close() async {
    await bind.cmRemoveDisconnectedConnection(connId: client.id);
    if (await bind.cmGetClientsLength() == 0) {
      windowManager.close();
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    NdFileSend.I.removeListener(_changed);
    _history.ended();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _noteAuthorized();
    if (client.disconnected) _history.ended();
    final state = !client.authorized
        ? NdConnState.incoming
        : client.disconnected
        ? NdConnState.ended
        : NdConnState.active;
    final approvePasswordOnly = gFFI.serverModel.approveMode == 'password';
    return Obx(
      () => NdConnectionView(
        state: state,
        name: client.name,
        peerId: client.peerId,
        kindLabel: _kindLabel(),
        showPermissions: _hasPermissions,
        permissions: _values,
        onPermissionChanged: (p, v) => _switch(p, v),
        since: _since,
        paused: _paused,
        events: List.of(_events),
        unreadChat: client.unreadChatMessageCount.value,
        onAllow: approvePasswordOnly
            ? null
            : () => gFFI.serverModel.sendLoginResponse(client, true),
        onReject: () {
          _history.declined();
          bind.cmCloseConnection(connId: client.id);
        },
        onChat: () {
          if (client.type_() == ClientType.file) {
            gFFI.chatModel.toggleCMFilePage();
          } else {
            gFFI.chatModel.toggleCMChatPage(MessageKey(client.peerId, client.id));
          }
        },
        onTogglePause: _hasPermissions && _canModify ? _togglePause : null,
        onEnd: () => bind.cmCloseConnection(connId: client.id),
        onClose: _close,
        onSendFile: isWindows && client.type_() == ClientType.remote && !client.disconnected
            ? () => NdFileSend.I.pickDesktop(client.id)
            : null,
        outgoing: NdFileSend.I.of(client.id),
        onHideOutgoing: () => NdFileSend.I.hide(client.id),
      ),
    );
  }
}
