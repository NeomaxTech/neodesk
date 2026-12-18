import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/formatter/id_formatter.dart';
import 'package:flutter_hbb/common/widgets/login.dart' show loginDialog;
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/connection_page.dart' show OnlineStatusWidget;
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:get/get.dart';

import '../l10n.dart';
import '../pages/main_screen.dart';
import '../widgets/widgets.dart';
import 'ab_live.dart';
import 'first_run_live.dart';
import 'history_live.dart';
import 'live_common.dart';
import 'peer_thumbs.dart';
import 'settings_live.dart';

/// The technician's main window content (the "home" tab): nav rail with
/// Connect, Address book and Settings.
class NdHomeLive extends StatefulWidget {
  const NdHomeLive({super.key, this.notices});

  /// Upstream notices (install, update, permissions, preset password).
  final Widget? notices;

  @override
  State<NdHomeLive> createState() => _NdHomeLiveState();
}

enum _Section { connect, addressBook, history, settings }

class _NdHomeLiveState extends State<NdHomeLive> {
  final _idController = IDTextEditingController();
  _Section _section = _Section.connect;

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    // connect() and the address book fill the ID field through GetX.
    Get.put<IDTextEditingController>(_idController);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ndShowFirstRunDoneOnce(context);
    });
    NdPeerThumbs.init().then((_) {
      if (mounted) setState(() {});
    });
    // NeoDesk: the ID field starts empty; the last ID is not filled in for the next
    // person at this computer. Recent devices are listed below it.
  }

  @override
  void dispose() {
    if (Get.isRegistered<IDTextEditingController>() &&
        identical(Get.find<IDTextEditingController>(), _idController)) {
      Get.delete<IDTextEditingController>();
    }
    _idController.dispose();
    super.dispose();
  }

  List<_Section> get _sections => [
    _Section.connect,
    if (!bind.isIncomingOnly()) _Section.addressBook,
    _Section.history,
    if (!bind.isDisableSettings()) _Section.settings,
  ];

  NdNavItem _item(_Section s) {
    final t = NdL.s;
    return switch (s) {
      _Section.connect => NdNavItem(icon: Icons.desktop_windows_outlined, label: t.navConnect),
      _Section.addressBook => NdNavItem(icon: Icons.menu_book_outlined, label: t.navAddressBook),
      _Section.history => NdNavItem(icon: Icons.history, label: t.navHistory),
      _Section.settings => NdNavItem(icon: Icons.tune, label: t.navSettings),
    };
  }

  @override
  Widget build(BuildContext context) {
    final sections = _sections;
    final selected = sections.indexOf(_section).clamp(0, sections.length - 1);
    // Upstream's remote-block wrapper is a loose Stack: without expand this
    // Stack would size to the offstage widget (0×0) and draw nothing.
    return Stack(
      fit: StackFit.expand,
      children: [
        // Keeps stateGlobal.svcStatus fresh; we draw the status ourselves.
        const Offstage(child: OnlineStatusWidget()),
        Positioned.fill(
          child: NdShell(
            items: [for (final s in sections) _item(s)],
            selected: selected,
            onSelected: (i) => setState(() => _section = sections[i]),
            profile: Obx(() {
              final user = gFFI.userModel;
              final signedIn = user.userName.value.isNotEmpty;
              return NdShellProfile(
                name: signedIn ? user.displayNameOrUserName : NdL.s.guest,
                role: signedIn ? NdL.s.signedInRole : NdL.s.guestHint,
                server: ndServerState(),
                onStartService: () => start_service(true),
              );
            }),
            child: IndexedStack(
              index: selected,
              children: [
                for (final s in sections)
                  switch (s) {
                    _Section.connect => _NdMainLive(
                      idController: _idController,
                      notices: widget.notices,
                      onOpenAddressBook: sections.contains(_Section.addressBook)
                          ? () => setState(() => _section = _Section.addressBook)
                          : null,
                    ),
                    _Section.addressBook => const NdAddressBookLive(onSignIn: loginDialog),
                    _Section.history => const NdHistoryLive(),
                    _Section.settings => const NdSettingsLive(),
                  },
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _NdMainLive extends StatefulWidget {
  const _NdMainLive({required this.idController, this.notices, this.onOpenAddressBook});
  final IDTextEditingController idController;
  final Widget? notices;
  final VoidCallback? onOpenAddressBook;

  @override
  State<_NdMainLive> createState() => _NdMainLiveState();
}

class _NdMainLiveState extends State<_NdMainLive> {
  Timer? _onlineTimer;

  @override
  void initState() {
    super.initState();
    bind.mainLoadRecentPeers();
    _onlineTimer = Timer.periodic(const Duration(seconds: 30), (_) => _queryOnlines());
    WidgetsBinding.instance.addPostFrameCallback((_) => _queryOnlines());
    gFFI.recentPeersModel.addListener(_recentChanged);
  }

  @override
  void dispose() {
    _onlineTimer?.cancel();
    gFFI.recentPeersModel.removeListener(_recentChanged);
    super.dispose();
  }

  int _lastCount = -1;

  void _recentChanged() {
    final n = gFFI.recentPeersModel.peers.length;
    if (n != _lastCount) {
      _lastCount = n;
      _queryOnlines();
    }
  }

  void _queryOnlines() {
    final ids = gFFI.recentPeersModel.peers.take(8).map((p) => p.id).toList();
    if (ids.isNotEmpty) bind.queryOnlines(ids: ids);
  }

  NdRecentDevice _device(Peer p) {
    final name = p.alias.isNotEmpty
        ? p.alias
        : (p.hostname.isNotEmpty ? p.hostname : ndFormatId(p.id));
    final words = '${p.alias} ${p.hostname}'.toLowerCase();
    final kind = p.platform == kPeerPlatformMacOS
        ? NdDeviceKind.mac
        : RegExp(r'laptop|notebook|book|ноут|thinkpad|zenbook|ideapad|latitude')
                .hasMatch(words)
            ? NdDeviceKind.laptop
            : NdDeviceKind.desktop;
    return NdRecentDevice(
      id: p.id,
      name: name,
      status: p.online ? NdStatus.online : NdStatus.offline,
      kind: kind,
      thumb: NdPeerThumbs.of(p.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = gFFI.serverModel;
    return AnimatedBuilder(
      animation: Listenable.merge([
        model,
        model.serverId,
        model.serverPasswd,
        gFFI.recentPeersModel,
      ]),
      builder: (context, _) {
        final showOneTime =
            model.approveMode != 'click' && model.verificationMethod != kUsePermanentPassword;
        return NdMainView(
          myId: ndRawId(model.serverId.text),
          password: showOneTime ? model.serverPasswd.text : null,
          onRefreshPassword: () => bind.mainUpdateTemporaryPassword(),
          idController: widget.idController,
          onConnect: (id) => connect(context, id),
          onTransferFiles: (id) => connect(context, id, isFileTransfer: true),
          recent: [for (final p in gFFI.recentPeersModel.peers.take(8)) _device(p)],
          onOpenRecent: (id) => connect(context, id),
          onOpenAddressBook: widget.onOpenAddressBook,
          showThisComputer: !bind.isOutgoingOnly(),
          showConnect: !bind.isIncomingOnly(),
          notices: widget.notices,
        );
      },
    );
  }
}
