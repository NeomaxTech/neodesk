import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/shared_state.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/chat_model.dart';
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';

import '../pages/session_bar.dart';
import 'live_common.dart';

/// The technician's session bar on top of the remote screen. Replaces the
/// icon toolbar when it is docked at the top or bottom; [more] holds the
/// upstream menus (displays, quality, keyboard, recording, pin).
class NdSessionBarLive extends StatefulWidget {
  const NdSessionBarLive({super.key, required this.id, required this.ffi, required this.more});

  final String id;
  final FFI ffi;
  final Widget more;

  @override
  State<NdSessionBarLive> createState() => _NdSessionBarLiveState();
}

class _NdSessionBarLiveState extends State<NdSessionBarLive> {
  /// The toolbar is rebuilt when it hides and shows; the session start must
  /// survive that.
  static final Map<String, DateTime> _starts = {};
  bool _moreOpen = false;

  FFI get ffi => widget.ffi;

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    _starts.putIfAbsent(widget.id, DateTime.now);
  }

  String _name() {
    final alias = bind.mainGetPeerOptionSync(id: widget.id, key: 'alias');
    if (alias.isNotEmpty) return alias;
    final host = ffi.ffiModel.pi.hostname;
    return host.isNotEmpty ? host : widget.id;
  }

  String? _resolution() {
    final pi = ffi.ffiModel.pi;
    final i = pi.currentDisplay;
    if (i < 0 || i >= pi.displays.length) return null;
    final d = pi.displays[i];
    if (d.width <= 0 || d.height <= 0) return null;
    return '${d.width}×${d.height}';
  }

  bool? _direct() {
    final tag = ConnectionTypeState.tag(widget.id);
    if (!Get.isRegistered<ConnectionType>(tag: tag)) return null;
    final v = ConnectionTypeState.find(widget.id).direct.value;
    if (v == ConnectionType.strDirect) return true;
    if (v == ConnectionType.strIndirect) return false;
    return null;
  }

  Future<void> _setViewOnly(bool value) async {
    final model = ffi.ffiModel;
    if (model.viewOnly == value) return;
    await bind.sessionToggleOption(sessionId: ffi.sessionId, value: kOptionToggleViewOnly);
    final viewOnly = await bind.sessionGetToggleOption(
      sessionId: ffi.sessionId,
      arg: kOptionToggleViewOnly,
    );
    model.setViewOnly(widget.id, viewOnly ?? value);
    final showMyCursor = await bind.sessionGetToggleOption(
      sessionId: ffi.sessionId,
      arg: kOptionToggleShowMyCursor,
    );
    model.setShowMyCursor(showMyCursor ?? value);
  }

  void _chat() {
    ffi.chatModel.changeCurrentKey(MessageKey(ffi.id, ChatModel.clientModeID));
    ffi.chatModel.toggleChatOverlay();
  }

  void _files() {
    final connToken = bind.sessionGetConnToken(sessionId: ffi.sessionId);
    connect(
      context,
      widget.id,
      loginMethod:
          bind.sessionGetCommonSync(sessionId: ffi.sessionId, key: 'login_method', param: '') ?? '',
      isFileTransfer: true,
      connToken: connToken,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([ffi.ffiModel, ffi.qualityMonitorModel]),
      builder: (context, _) {
        // The route (direct or relay) is an Rx once the session registers it;
        // Obx must read an Rx, so it only wraps the bar when one exists.
        if (Get.isRegistered<ConnectionType>(tag: ConnectionTypeState.tag(widget.id))) {
          return Obx(() => _bar(_direct()));
        }
        return _bar(null);
      },
    );
  }

  Widget _bar(bool? direct) {
    final model = ffi.ffiModel;
    final pi = model.pi;
    final canControl = versionCmp(pi.version, '1.2.0') >= 0 && model.keyboard;
    final isDefault = ffi.connType == ConnType.defaultConn;
    return NdSessionBar(
      name: _name(),
      peerId: widget.id,
      latency: ffi.qualityMonitorModel.data.delay,
      direct: direct,
      resolution: _resolution(),
      since: _starts[widget.id] ?? DateTime.now(),
      viewOnly: model.viewOnly,
      onViewOnlyChanged: canControl ? _setViewOnly : null,
      onChat: _chat,
      onFiles: isDefault && isDesktop ? _files : null,
      onCtrlAltDel: model.keyboard && !model.viewOnly && pi.platform != kPeerPlatformAndroid
          ? () => bind.sessionCtrlAltDel(sessionId: ffi.sessionId)
          : null,
      onEnd: () => closeConnection(id: widget.id),
      more: widget.more,
      moreOpen: _moreOpen,
      onToggleMore: () => setState(() => _moreOpen = !_moreOpen),
    );
  }
}
