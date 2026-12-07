import 'dart:async';

import 'package:dash_chat_2/dash_chat_2.dart' show ChatMessage;
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/mobile/pages/home_page.dart' show PageShape;
import 'package:flutter_hbb/mobile/pages/server_page.dart';
import 'package:flutter_hbb/models/chat_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';

import '../l10n.dart';
import '../pages/history_screen.dart' show ndHistDuration;
import '../pages/mobile_active_screen.dart';
import '../pages/mobile_consent_screen.dart';
import '../pages/mobile_share_screen.dart';
import '../widgets/widgets.dart';
import 'file_incoming_live.dart';
import 'file_send_live.dart';
import 'history_live.dart';
import 'live_common.dart';

/// What the phone remembers about one incoming connection while the app
/// runs: its log, when it started and ended, and its history record.
class _Track {
  _Track(this.client) : history = NdIncomingHistory(client);

  Client client;
  final NdIncomingHistory history;
  final List<NdEvent> events = [];
  DateTime? since;
  DateTime? endedAt;
  bool declined = false;
  bool dismissed = false;

  bool get started => since != null;

  void log(String text) {
    events.add(NdEvent(time: ndClock(DateTime.now()), text: text));
    history.log(text);
  }
}

bool get _canModify => bind.mainGetBuildinOption(key: kOptionEnablePermChangeInAcceptWindow) != 'N';

String _permsText(Client c) {
  final mo = NdL.mo;
  if (c.type_() == ClientType.file) return NdL.s.fileTransferOnly;
  return [
    mo.permShortScreen,
    if (c.keyboard) mo.permShortControl,
    if (c.file) mo.permShortFiles,
  ].join(', ');
}

/// Follows the server model's clients on the phone and keeps their logs and
/// history; the consent screen and "My screen" read from it.
class NdMobileClients extends ChangeNotifier {
  NdMobileClients._() {
    gFFI.serverModel.addListener(_sync);
    NdFileIncoming.I;
  }

  static NdMobileClients? _instance;
  static NdMobileClients get I => _instance ??= NdMobileClients._();

  final Map<int, _Track> _tracks = {};

  void _sync() {
    final now = DateTime.now();
    final seen = <int>{};
    for (final c in List.of(gFFI.serverModel.clients)) {
      seen.add(c.id);
      final t = _tracks.putIfAbsent(c.id, () => _Track(c))..client = c;
      if (c.authorized && !t.started && !c.disconnected) {
        t.since = now;
        t.events.add(NdEvent(
          time: ndClock(now),
          text: NdStrings.fill(NdL.mo.evConnected, {'name': c.name, 'perms': _permsText(c)}),
        ));
        t.history.started(t.events.last.text);
      }
      if (c.disconnected && t.endedAt == null) _end(t, now);
    }
    for (final t in _tracks.values) {
      if (!seen.contains(t.client.id) && t.endedAt == null) _end(t, now);
    }
    // Forget what nobody will look at again.
    _tracks.removeWhere((id, t) => !seen.contains(id) && (!t.started || t.dismissed));
    notifyListeners();
  }

  void _end(_Track t, DateTime now) {
    t.endedAt = now;
    if (!t.started) {
      if (!t.declined) t.history.ended();
      t.dismissed = true;
      return;
    }
    t.history.ended();
  }

  _Track? _track(Client c) => _tracks[c.id];

  /// The connection on screen now, if any.
  _Track? get active {
    for (final t in _tracks.values) {
      if (t.started && t.endedAt == null) return t;
    }
    return null;
  }

  /// A finished session the person hasn't closed yet.
  _Track? get ended {
    for (final t in _tracks.values) {
      if (t.started && t.endedAt != null && !t.dismissed) return t;
    }
    return null;
  }

  /// A request waiting for an answer.
  Client? get pending =>
      gFFI.serverModel.clients.where((c) => !c.authorized && !c.disconnected).firstOrNull;

  void setPermission(Client c, String name, bool v, {String? logText}) {
    if (!_canModify) return;
    bind.cmSwitchPermission(connId: c.id, name: name, enabled: v);
    switch (name) {
      case 'keyboard':
        c.keyboard = v;
      case 'file':
        c.file = v;
    }
    final t = _track(c);
    if (logText != null && t != null) t.log(logText);
    notifyListeners();
  }

  void allow(Client c) {
    gFFI.serverModel.sendLoginResponse(c, true);
  }

  void decline(Client c) {
    final t = _tracks.putIfAbsent(c.id, () => _Track(c));
    t.declined = true;
    t.history.declined();
    gFFI.serverModel.sendLoginResponse(c, false);
  }

  void stop(Client c) {
    bind.cmCloseConnection(connId: c.id);
    gFFI.invokeMethod('cancel_notification', c.id);
  }

  void dismiss(_Track t) {
    t.dismissed = true;
    if (gFFI.serverModel.clients.any((c) => c.id == t.client.id && c.disconnected)) {
      bind.cmRemoveDisconnectedConnection(connId: t.client.id);
    }
    notifyListeners();
  }
}

/// Shows the full-screen request instead of upstream's dialog. It closes by
/// itself once the request is answered or the technician gives up.
final Set<int> _consentOpen = {};

void ndShowMobileConsent(Client client) {
  NdMobileClients.I;
  final nav = globalKey.currentState;
  if (nav == null || _consentOpen.contains(client.id)) return;
  _consentOpen.add(client.id);
  nav
      .push(MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _ConsentLive(client: client),
      ))
      .whenComplete(() => _consentOpen.remove(client.id));
}

class _ConsentLive extends StatefulWidget {
  const _ConsentLive({required this.client});
  final Client client;

  @override
  State<_ConsentLive> createState() => _ConsentLiveState();
}

class _ConsentLiveState extends State<_ConsentLive> {
  static const _wait = 60;
  int _left = _wait;
  Timer? _timer;
  bool _closed = false;

  Client get client => widget.client;

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    gFFI.serverModel.addListener(_check);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_left <= 1) {
        _decline();
      } else {
        setState(() => _left--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    gFFI.serverModel.removeListener(_check);
    super.dispose();
  }

  /// Answered elsewhere, or the technician gave up.
  void _check() {
    final still = gFFI.serverModel.clients.any((c) => c.id == client.id && !c.authorized && !c.disconnected);
    if (!still) _close();
  }

  void _close() {
    _timer?.cancel();
    if (_closed || !mounted) return;
    _closed = true;
    final route = ModalRoute.of(context);
    if (route == null) return;
    if (route.isCurrent) {
      Navigator.of(context).pop();
    } else {
      _consentOpen.remove(client.id);
      Navigator.of(context).removeRoute(route);
    }
  }

  void _decline() {
    _timer?.cancel();
    NdMobileClients.I.decline(client);
    _close();
  }

  void _allow() {
    _timer?.cancel();
    NdMobileClients.I.allow(client);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final remote = client.type_() == ClientType.remote;
    final m = NdMobileClients.I;
    return NdMobileConsentView(
      name: client.name.isEmpty ? ndFormatId(client.peerId) : client.name,
      peerId: client.peerId,
      control: client.keyboard,
      files: client.file,
      filesOnly: client.type_() == ClientType.file,
      showPermissions: remote,
      onControl: _canModify
          ? (v) => setState(() => m.setPermission(client, 'keyboard', v))
          : null,
      onFiles: _canModify ? (v) => setState(() => m.setPermission(client, 'file', v)) : null,
      onAllow: gFFI.serverModel.approveMode == 'password' ? null : _allow,
      onDecline: _decline,
      secondsLeft: _left,
      onClose: _close,
    );
  }
}

/// "My screen" tab: access on or off, or the session while someone is
/// connected, or how it ended.
class NdMobileSharePage extends StatefulWidget implements PageShape {
  NdMobileSharePage({super.key});

  @override
  final title = NdL.mo.navMyScreen;

  @override
  final icon = const Icon(Icons.smartphone);

  /// Upstream's password and approval menu, shown in our top bar.
  @override
  final appBarActions = ServerPage().appBarActions;

  @override
  State<NdMobileSharePage> createState() => _NdMobileSharePageState();
}

class _NdMobileSharePageState extends State<NdMobileSharePage> {
  Timer? _idTimer;
  final _chat = TextEditingController();
  NdActiveTab _tab = NdActiveTab.chat;
  bool _busy = false;

  ServerModel get sm => gFFI.serverModel;

  @override
  void initState() {
    super.initState();
    NdMobileClients.I.addListener(_changed);
    gFFI.chatModel.addListener(_changed);
    sm.addListener(_changed);
    NdFileSend.I.addListener(_changed);
    _idTimer = periodic_immediate(const Duration(seconds: 3), () async {
      await sm.fetchID();
    });
    sm.checkAndroidPermission();
  }

  @override
  void dispose() {
    _idTimer?.cancel();
    NdMobileClients.I.removeListener(_changed);
    gFFI.chatModel.removeListener(_changed);
    sm.removeListener(_changed);
    NdFileSend.I.removeListener(_changed);
    _chat.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  bool get _scamFirst =>
      gFFI.userModel.userName.value.isEmpty && bind.mainGetLocalOption(key: 'show-scam-warning') != 'N';

  bool get _hideStop => bind.mainGetBuildinOption(key: kOptionHideStopService) == 'Y';

  Future<void> _toggle() async {
    if (!sm.isStart && _scamFirst) {
      showScamWarning(context, sm);
      return;
    }
    setState(() => _busy = true);
    try {
      await sm.toggleService();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<NdAndroidPerm> _perms() {
    final mo = NdL.mo;
    return [
      NdAndroidPerm(
        icon: Icons.screen_share_outlined,
        title: mo.permScreen,
        why: mo.permScreenWhy,
        granted: sm.mediaOk,
        onFix: _toggle,
        fixLabel: mo.permAllow,
      ),
      NdAndroidPerm(
        icon: Icons.touch_app_outlined,
        title: mo.permInput,
        why: mo.permInputWhy,
        granted: sm.inputOk,
        onFix: sm.toggleInput,
        fixLabel: mo.permOpen,
      ),
      NdAndroidPerm(
        icon: Icons.folder_outlined,
        title: mo.permFiles,
        why: mo.permFilesWhy,
        granted: sm.fileOk,
        onFix: sm.toggleFile,
        fixLabel: mo.permAllow,
      ),
    ];
  }

  void _send(Client c) {
    final text = _chat.text.trim();
    if (text.isEmpty) return;
    final chat = gFFI.chatModel;
    final key = MessageKey(c.peerId, c.id);
    if (chat.currentKey != key) chat.changeCurrentKey(key);
    chat.send(ChatMessage(text: text, user: chat.me, createdAt: DateTime.now()));
    _chat.clear();
  }

  List<NdChatLine> _lines(Client c) {
    final chat = gFFI.chatModel;
    final body = chat.messages[MessageKey(c.peerId, c.id)];
    if (body == null) return const [];
    return [
      for (final m in body.chatMessages.reversed)
        NdChatLine(mine: m.user.id == chat.me.id, text: m.text, time: ndClock(m.createdAt)),
    ];
  }

  Widget _active(_Track t) {
    final c = t.client;
    final m = NdMobileClients.I;
    final remote = c.type_() == ClientType.remote;
    if (_tab == NdActiveTab.chat && c.unreadChatMessageCount.value > 0) {
      gFFI.chatModel.mobileClearClientUnread(c.id);
    }
    final name = c.name.isEmpty ? ndFormatId(c.peerId) : c.name;
    return NdMobileActiveView(
      name: name,
      control: c.keyboard,
      filesOnly: c.type_() == ClientType.file,
      since: t.since,
      tab: _tab,
      onTab: (v) => setState(() => _tab = v),
      messages: _lines(c),
      chatController: _chat,
      chatFocus: gFFI.chatModel.inputNode,
      onSend: () => _send(c),
      events: List.of(t.events),
      unread: _tab == NdActiveTab.chat ? 0 : c.unreadChatMessageCount.value,
      onToggleControl: remote && _canModify
          ? () => m.setPermission(
                c,
                'keyboard',
                !c.keyboard,
                logText: c.keyboard
                    ? NdStrings.fill(NdL.mo.evTook, {'name': name})
                    : NdL.mo.evGave,
              )
          : null,
      onStop: () => m.stop(c),
      onSendFile: remote && isAndroid ? () => NdFileSend.I.pick(c.id) : null,
      outgoing: NdFileSend.I.of(c.id),
      onHideOutgoing: () => NdFileSend.I.hide(c.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = NdMobileClients.I;
    final active = m.active;
    if (active != null) return _active(active);
    final ended = m.ended;
    if (ended != null) {
      final d = ended.endedAt!.difference(ended.since!);
      return NdMobileEndedView(summary: ndHistDuration(d), onDone: () => m.dismiss(ended));
    }
    final pending = m.pending;
    final password = sm.serverPasswd.text;
    final actions = widget.appBarActions;
    return NdMobileShareView(
      on: sm.isStart,
      id: sm.serverId.text.replaceAll(RegExp(r'\s'), ''),
      password: password.isEmpty || password == '-' ? null : password,
      onNewPassword: () => bind.mainUpdateTemporaryPassword(),
      onTurnOn: _toggle,
      onTurnOff: _hideStop ? null : _toggle,
      busy: _busy,
      perms: _perms(),
      onShowRequest: pending == null ? null : () => sm.showLoginDialog(pending),
      menu: actions.isEmpty ? null : actions.first,
    );
  }
}
