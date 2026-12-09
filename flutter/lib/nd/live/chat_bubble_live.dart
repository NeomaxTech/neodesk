import 'dart:async';

import 'package:collection/collection.dart';
import 'package:dash_chat_2/dash_chat_2.dart' show ChatMessage;
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/chat_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';

import '../features.dart';
import '../l10n.dart';

const ndChatBubbleKey = 'nd-chat-bubble';
const ndChatNotifKey = 'nd-chat-notif';

bool get ndChatNotif => bind.mainGetLocalOption(key: ndChatNotifKey) != 'N';

/// On the phone being controlled: while Neo Desk is not on screen, the
/// technician's chat messages show in a small window over other apps and as a
/// notification with a reply field.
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
    NdHooks.chatReply = _onReply;
  }

  Future<void> setNotif(bool v) async {
    await bind.mainSetLocalOption(key: ndChatNotifKey, value: v ? 'Y' : 'N');
    if (!v) unawaited(_clearNotif());
  }

  Future<void> _clearNotif() async {
    try {
      await gFFI.invokeMethod('nd_chat_notify_clear');
    } catch (_) {}
  }

  void _onReply(int id, String text) {
    final client = gFFI.serverModel.clients.firstWhereOrNull((c) => c.id == id);
    if (client == null) return;
    final chat = gFFI.chatModel;
    final key = MessageKey(client.peerId, client.id);
    if (chat.currentKey != key) chat.changeCurrentKey(key);
    chat.send(ChatMessage(text: text, user: chat.me, createdAt: DateTime.now()));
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
    if (_onScreen) {
      unawaited(_hide());
      unawaited(_clearNotif());
    }
  }

  Future<void> _hide() async {
    try {
      await gFFI.invokeMethod('nd_chat_bubble_hide');
    } catch (_) {}
  }

  void _onMessage(int id, String text) {
    if (_onScreen || text.trim().isEmpty) return;
    final client = gFFI.serverModel.clients.firstWhereOrNull((c) => c.id == id);
    final name = client == null ? '' : (client.name.isNotEmpty ? client.name : client.peerId);
    if (ndChatNotif) {
      final mo = NdL.mo;
      unawaited(gFFI.invokeMethod('nd_chat_notify', {
        'id': id,
        'name': name,
        'text': text,
        'me': mo.chatNotifMe,
        'reply': mo.chatNotifReply,
        'channel': mo.chatNotifChannel,
      }).catchError((e) {
        debugPrint('nd chat notify: $e');
        return false;
      }));
    }
    unawaited(() async {
      if (!await on()) return;
      try {
        await gFFI.invokeMethod('nd_chat_bubble', {'name': name, 'text': text});
      } catch (e) {
        debugPrint('nd chat bubble: $e');
      }
    }());
  }
}
