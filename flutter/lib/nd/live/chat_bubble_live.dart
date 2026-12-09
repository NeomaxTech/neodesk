import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/platform_model.dart';

import '../features.dart';

const ndChatBubbleKey = 'nd-chat-bubble';

/// On the phone being controlled: the technician's chat messages in a small
/// window over other apps while Neo Desk is not on screen.
class NdChatBubble with WidgetsBindingObserver {
  NdChatBubble._();

  static final NdChatBubble I = NdChatBubble._();

  bool _started = false;
  bool _onScreen = true;

  bool get wanted => bind.mainGetLocalOption(key: ndChatBubbleKey) == 'Y';

  /// On only with Android's "Display over other apps" permission.
  Future<bool> on() async => wanted && await AndroidPermissionManager.check(kSystemAlertWindow);

  void start() {
    if (_started || !isAndroid) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    NdHooks.chatIn = _onMessage;
  }

  /// Turning it on asks Android for the permission first.
  Future<void> set(bool v) async {
    if (v && !await AndroidPermissionManager.check(kSystemAlertWindow)) {
      if (!await AndroidPermissionManager.request(kSystemAlertWindow)) return;
    }
    await bind.mainSetLocalOption(key: ndChatBubbleKey, value: v ? 'Y' : 'N');
    if (!v) unawaited(_hide());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _onScreen = state == AppLifecycleState.resumed;
    if (_onScreen) unawaited(_hide());
  }

  Future<void> _hide() async {
    try {
      await gFFI.invokeMethod('nd_chat_bubble_hide');
    } catch (_) {}
  }

  void _onMessage(int id, String text) {
    if (_onScreen || text.trim().isEmpty) return;
    unawaited(() async {
      if (!await on()) return;
      final client = gFFI.serverModel.clients.firstWhereOrNull((c) => c.id == id);
      final name = client == null ? '' : (client.name.isNotEmpty ? client.name : client.peerId);
      try {
        await gFFI.invokeMethod('nd_chat_bubble', {'name': name, 'text': text});
      } catch (e) {
        debugPrint('nd chat bubble: $e');
      }
    }());
  }
}
