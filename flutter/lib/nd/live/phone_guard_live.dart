import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/platform_model.dart';

import '../l10n.dart';
import '../pages/mobile_lock_screen.dart';

const ndHideRecentsKey = 'nd-hide-recents';
const ndAppLockKey = 'nd-app-lock';

/// The phone app's privacy: hidden from recents and screenshots, and locked
/// behind the phone's fingerprint, face or PIN when opened.
class NdPhoneGuard with WidgetsBindingObserver {
  NdPhoneGuard._();

  static final NdPhoneGuard I = NdPhoneGuard._();

  /// Away this long, the app locks again on return.
  static const _grace = Duration(seconds: 60);

  bool _started = false;
  bool _authing = false;
  DateTime? _away;
  OverlayEntry? _lock;
  final _busy = ValueNotifier(false);

  bool get hideRecents => bind.mainGetLocalOption(key: ndHideRecentsKey) != 'N';
  bool get lockOn => bind.mainGetLocalOption(key: ndAppLockKey) == 'Y';

  void start() {
    if (_started || !isAndroid) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    unawaited(_secure(hideRecents));
    if (lockOn) WidgetsBinding.instance.addPostFrameCallback((_) => _showLock());
  }

  Future<void> _secure(bool on) async {
    try {
      await gFFI.invokeMethod('nd_secure_window', {'on': on});
    } catch (e) {
      debugPrint('nd secure window: $e');
    }
  }

  Future<void> setHideRecents(bool on) async {
    await bind.mainSetLocalOption(key: ndHideRecentsKey, value: on ? 'Y' : 'N');
    await _secure(on);
  }

  /// Turning the lock on or off needs the phone's confirmation.
  Future<void> setLock(bool on) async {
    if (on) {
      final available = await gFFI.invokeMethodWithResult<bool>('nd_lock_available') ?? false;
      if (!available) {
        showToast(NdL.mo.setLockNoScreen);
        return;
      }
    }
    if (!await _auth()) return;
    await bind.mainSetLocalOption(key: ndAppLockKey, value: on ? 'Y' : 'N');
  }

  Future<bool> _auth() async {
    if (_authing) return false;
    _authing = true;
    try {
      return await gFFI.invokeMethodWithResult<bool>('nd_unlock', {
            'title': NdL.mo.lockPrompt,
            'subtitle': NdL.mo.lockText,
          }) ??
          false;
    } catch (e) {
      debugPrint('nd unlock: $e');
      return false;
    } finally {
      _authing = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_authing) return;
    if (state == AppLifecycleState.paused) {
      _away ??= DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final away = _away;
      _away = null;
      if (lockOn && away != null && DateTime.now().difference(away) >= _grace) _showLock();
    }
  }

  void _showLock() {
    if (_lock != null) return;
    final overlay = globalKey.currentState?.overlay;
    if (overlay == null) return;
    _lock = OverlayEntry(
      builder: (_) => ValueListenableBuilder<bool>(
        valueListenable: _busy,
        builder: (_, busy, __) => NdMobileLockView(busy: busy, onUnlock: _unlock),
      ),
    );
    overlay.insert(_lock!);
    unawaited(_unlock());
  }

  Future<void> _unlock() async {
    _busy.value = true;
    final ok = await _auth();
    _busy.value = false;
    if (!ok) return;
    _lock?.remove();
    _lock = null;
  }
}
