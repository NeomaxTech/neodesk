import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart' show isAndroid;
import 'package:flutter_hbb/mobile/pages/home_page.dart' show PageShape;
import 'package:flutter_hbb/models/platform_model.dart';

import '../l10n.dart';
import '../pages/mobile_shell.dart';
import 'live_common.dart';
import 'mobile_client_live.dart';
import 'mobile_live.dart';
import 'mobile_settings_live.dart';
import 'chat_bubble_live.dart';
import 'phone_guard_live.dart';

/// Tabs of the phone app: Connect, My screen, Settings. Upstream's chat tab
/// goes away; chat lives in the session screens.
List<PageShape> ndMobilePages() {
  ndInitLocale();
  // The phone shares its own screen on Android only; on the iPhone that comes
  // later with ReplayKit.
  if (isAndroid) NdMobileClients.I;
  if (isAndroid && !bind.isOutgoingOnly()) NdChatBubble.I.start();
  NdPhoneGuard.I.start();
  return [
    if (!bind.isIncomingOnly()) NdMobileConnectPage(),
    if (isAndroid && !bind.isOutgoingOnly()) NdMobileSharePage(),
    NdMobileSettingsPage(),
  ];
}

NdBottomItem _item(PageShape p) {
  final mo = NdL.mo;
  if (p is NdMobileConnectPage) return NdBottomItem(icon: Icons.desktop_windows_outlined, label: mo.navConnect);
  if (p is NdMobileSharePage) return NdBottomItem(icon: Icons.smartphone, label: mo.navMyScreen);
  return NdBottomItem(icon: Icons.tune, label: mo.navSettings);
}

/// The phone app's frame around the tabs. Upstream tabs not redrawn yet
/// keep their app bar with its menu.
Widget ndMobileHome({
  required List<PageShape> pages,
  required int selected,
  required ValueChanged<int> onSelected,
}) {
  final index = selected.clamp(0, pages.length - 1);
  final page = pages[index];
  final ours = page is NdMobileConnectPage || page is NdMobileSharePage || page is NdMobileSettingsPage;
  final share = pages.indexWhere((p) => p is NdMobileSharePage);
  ndMobileShowShare = share < 0 ? null : () => onSelected(share);
  return PopScope(
    canPop: index == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && index != 0) onSelected(0);
    },
    child: Scaffold(
      appBar: ours
          ? null
          : AppBar(
              centerTitle: true,
              title: Text(_item(page).label),
              actions: page.appBarActions,
            ),
      bottomNavigationBar: NdBottomNav(
        items: [for (final p in pages) _item(p)],
        selected: index,
        onSelected: onSelected,
      ),
      body: page,
    ),
  );
}
