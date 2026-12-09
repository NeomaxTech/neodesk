import 'dart:async';

import 'package:dash_chat_2/dash_chat_2.dart' show ChatMessage;
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/shared_state.dart';
import 'package:flutter_hbb/common/widgets/dialog.dart' show clientClose;
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/chat_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';

import '../features.dart';
import '../l10n.dart';
import '../pages/mobile_active_screen.dart' show NdChatLine;
import '../pages/mobile_files_screen.dart' show NdMobileChoiceSheet;
import '../pages/mobile_session_screen.dart';
import '../widgets/widgets.dart' show NdColors;
import 'file_offer_live.dart';
import 'live_common.dart';
import 'traffic_live.dart';

String _deviceName(String id) {
  final alias = bind.mainGetPeerOptionSync(id: id, key: 'alias');
  if (alias.isNotEmpty) return alias;
  final host = gFFI.ffiModel.pi.hostname;
  return host.isNotEmpty ? host : id;
}

/// The person on the other side, for the chat: the signed-in user there, or
/// the device.
String _personName(String id) {
  final user = gFFI.ffiModel.pi.username;
  return user.isNotEmpty ? user : _deviceName(id);
}

MessageKey _key(String id) => MessageKey(id, ChatModel.clientModeID);

List<NdChatLine> _lines(String id) {
  final chat = gFFI.chatModel;
  final body = chat.messages[_key(id)];
  if (body == null) return const [];
  return [
    for (final m in body.chatMessages.reversed)
      NdChatLine(mine: m.user.id == chat.me.id, text: m.text, time: ndClock(m.createdAt)),
  ];
}

void _send(String id, String text) {
  final t = text.trim();
  if (t.isEmpty) return;
  final chat = gFFI.chatModel;
  if (chat.currentKey != _key(id)) chat.changeCurrentKey(_key(id));
  chat.send(ChatMessage(text: t, user: chat.me, createdAt: DateTime.now()));
}

/// Wraps upstream's remote screen on the phone: our top bar, the signal
/// outline while in control, the chat toast and the chat sheet.
class NdMobileSessionFrame extends StatefulWidget {
  const NdMobileSessionFrame({super.key, required this.id, required this.child});
  final String id;
  final Widget child;

  @override
  State<NdMobileSessionFrame> createState() => _NdMobileSessionFrameState();
}

class _NdMobileSessionFrameState extends State<NdMobileSessionFrame> {
  int _seen = 0;
  bool _chatOpen = false;
  final _input = TextEditingController();
  late final _traffic = NdTrafficSaver(gFFI);

  String get id => widget.id;

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    gFFI.chatModel.addListener(_changed);
    gFFI.qualityMonitorModel.addListener(_changed);
    gFFI.ffiModel.addListener(_changed);
    _traffic.start();
  }

  @override
  void dispose() {
    NdLayout.sessionTopInset = 0;
    _traffic.stop();
    gFFI.chatModel.removeListener(_changed);
    gFFI.qualityMonitorModel.removeListener(_changed);
    gFFI.ffiModel.removeListener(_changed);
    _input.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  int _others(List<NdChatLine> lines) => lines.where((l) => !l.mine).length;

  bool? _direct() {
    final tag = ConnectionTypeState.tag(id);
    if (!Get.isRegistered<ConnectionType>(tag: tag)) return null;
    final v = ConnectionTypeState.find(id).direct.value;
    if (v == ConnectionType.strDirect) return true;
    if (v == ConnectionType.strIndirect) return false;
    return null;
  }

  Future<void> _openChat() async {
    setState(() {
      _chatOpen = true;
      _seen = _others(_lines(id));
    });
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: ListenableBuilder(
              listenable: gFFI.chatModel,
              builder: (context, _) {
                final lines = _lines(id);
                _seen = _others(lines);
                return NdMobileTechChat(
                  name: _personName(id),
                  messages: lines,
                  controller: _input,
                  onSend: () {
                    _send(id, _input.text);
                    _input.clear();
                  },
                  onQuick: (q) => _send(id, q),
                );
              },
            ),
          ),
        ),
      ),
    );
    if (mounted) {
      setState(() {
        _chatOpen = false;
        _seen = _others(_lines(id));
      });
    }
  }

  /// File transfer is its own connection on the phone: close this one, then
  /// open files once upstream has let go of the session.
  Future<void> _toFiles() async {
    final mo = NdL.mo;
    final go = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: NdMobileChoiceSheet(
          icon: Icons.folder_outlined,
          title: mo.sessFilesTitle,
          text: NdStrings.fill(mo.sessFilesText, {'name': _personName(id)}),
          okLabel: mo.sessFilesGo,
          cancelLabel: mo.sessFilesStay,
          onOk: () => Navigator.of(context).pop(true),
          onCancel: () => Navigator.of(context).pop(false),
        ),
      ),
    );
    if (go != true) return;
    final peer = id;
    closeConnection();
    for (var i = 0; i < 50 && gFFI.id.isNotEmpty; i++) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    await Future.delayed(const Duration(milliseconds: 200));
    final ctx = globalKey.currentContext;
    if (ctx != null && ctx.mounted) connect(ctx, peer, isFileTransfer: true);
  }

  /// Our bar's height for upstream's canvas maths; refit when it changes
  /// (rotation, status bar).
  void _syncInset() {
    final inset = MediaQuery.of(context).padding.top + NdMobileSessionTopBar.height;
    if (NdLayout.sessionTopInset == inset) return;
    NdLayout.sessionTopInset = inset;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) gFFI.canvasModel.updateViewStyle();
    });
  }

  @override
  Widget build(BuildContext context) {
    _syncInset();
    return Obx(_build);
  }

  Widget _build() {
    final model = gFFI.ffiModel;
    final connecting = !model.pi.isSet.value;
    final control = !connecting && model.keyboard && !model.viewOnly;
    final lines = _lines(id);
    final unread = _chatOpen ? 0 : (_others(lines) - _seen).clamp(0, 999);
    final lastOther = lines.lastWhere((l) => !l.mine, orElse: () => const NdChatLine(mine: true, text: '', time: ''));
    Widget bar(bool? direct) => NdMobileSessionTopBar(
          name: connecting ? id : _deviceName(id),
          control: control,
          connecting: connecting,
          latency: gFFI.qualityMonitorModel.data.delay,
          direct: direct,
          unread: unread,
          chatOpen: _chatOpen,
          onChat: connecting ? null : _openChat,
          onFiles: connecting || model.permissions['file'] == false ? null : _toFiles,
          onEnd: () => clientClose(gFFI.sessionId, gFFI),
        );
    final top = Get.isRegistered<ConnectionType>(tag: ConnectionTypeState.tag(id))
        ? Obx(() => bar(_direct()))
        : bar(null);
    return NdFileOfferListener(id: id, ffi: gFFI, child: Column(children: [
      top,
      Expanded(
        child: Stack(children: [
          Positioned.fill(
            child: MediaQuery.removePadding(context: context, removeTop: true, child: widget.child),
          ),
          if (control)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(border: Border.all(color: NdColors.of(context).signal, width: 2)),
                ),
              ),
            ),
          if (unread > 0 && !lastOther.mine)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: NdMobileChatToast(name: _personName(id), text: lastOther.text, onTap: _openChat),
            ),
        ]),
      ),
    ]));
  }
}

/// The bar under the remote screen. Display, more and the keyboard stay
/// upstream's, passed in by the page.
class NdMobileSessionToolbarLive extends StatefulWidget {
  const NdMobileSessionToolbarLive({
    super.key,
    required this.id,
    required this.onKeyboard,
    required this.onDisplay,
    required this.onMore,
    required this.onHide,
  });

  final String id;
  final VoidCallback onKeyboard;
  final VoidCallback onDisplay;
  final VoidCallback onMore;
  final VoidCallback onHide;

  @override
  State<NdMobileSessionToolbarLive> createState() => _NdMobileSessionToolbarLiveState();
}

class _NdMobileSessionToolbarLiveState extends State<NdMobileSessionToolbarLive> {
  String? _hint;
  Timer? _hintTimer;

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  void _toggleMode() {
    final model = gFFI.ffiModel;
    model.toggleTouchMode();
    bind.mainSetLocalOption(key: kOptionTouchMode, value: model.touchMode ? 'Y' : 'N');
    _hintTimer?.cancel();
    setState(() => _hint = model.touchMode ? NdL.mo.sessHintTouch : NdL.mo.sessHintMouse);
    _hintTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _hint = null);
    });
  }

  Future<void> _setViewOnly(bool value) async {
    final model = gFFI.ffiModel;
    if (model.viewOnly == value) return;
    await bind.sessionToggleOption(sessionId: gFFI.sessionId, value: kOptionToggleViewOnly);
    final viewOnly = await bind.sessionGetToggleOption(sessionId: gFFI.sessionId, arg: kOptionToggleViewOnly);
    model.setViewOnly(widget.id, viewOnly ?? value);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final model = gFFI.ffiModel;
    final pi = model.pi;
    final input = !model.viewOnly && model.keyboard;
    final keyboardSettings = bind.mainGetBuildinOption(key: kOptionHideToolbarKeyboardSettings) != 'Y';
    final canViewOnly = keyboardSettings && model.keyboard && versionCmp(pi.version, '1.2.0') >= 0;
    return NdMobileSessionToolbar(
      mouse: !model.touchMode,
      viewOnly: model.viewOnly,
      hint: _hint,
      onMode: input && keyboardSettings && !model.isPeerAndroid ? _toggleMode : null,
      onKeyboard: input ? widget.onKeyboard : null,
      onViewOnly: canViewOnly ? () => _setViewOnly(!model.viewOnly) : null,
      onAndroidKeys: input && model.isPeerAndroid
          ? () => gFFI.dialogManager.toggleMobileActionsOverlay(ffi: gFFI)
          : null,
      onCtrlAltDel: input && !model.isPeerAndroid && (pi.platform == kPeerPlatformLinux || pi.sasEnabled)
          ? () => bind.sessionCtrlAltDel(sessionId: gFFI.sessionId)
          : null,
      onDisplay: bind.mainGetBuildinOption(key: kOptionHideToolbarDisplaySettings) != 'Y' ? widget.onDisplay : null,
      onMore: widget.onMore,
      onHide: widget.onHide,
    );
  }
}
