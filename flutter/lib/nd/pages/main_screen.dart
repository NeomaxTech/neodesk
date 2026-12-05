import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';

/// Server status shown at the bottom of the nav rail.
enum NdServerState { online, connecting, offline, serviceStopped }

/// Technician window frame: nav rail on the left, the section on the right.
class NdShell extends StatelessWidget {
  const NdShell({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.items,
    required this.profile,
    required this.child,
  });

  final int selected;
  final ValueChanged<int> onSelected;
  final List<NdNavItem> items;
  final Widget profile;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return ColoredBox(
      color: c.surface,
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
          container: true,
          label: NdL.s.navSections,
          child: NdNavRail(
            width: 240,
            items: items,
            selected: selected,
            onSelected: onSelected,
            header: const NdWordmark(),
            footer: profile,
          ),
        ),
        Expanded(child: child),
      ]),
    );
  }
}

/// Bottom of the nav rail: account and server status, with "Start service"
/// when the service is stopped.
class NdShellProfile extends StatelessWidget {
  const NdShellProfile({
    super.key,
    required this.name,
    required this.role,
    required this.server,
    this.onStartService,
  });

  final String name;
  final String role;
  final NdServerState server;
  final VoidCallback? onStartService;

  @override
  Widget build(BuildContext context) {
    final s = NdL.s;
    final label = switch (server) {
      NdServerState.online => s.serverOnline,
      NdServerState.connecting => s.serverConnecting,
      NdServerState.offline => s.serverOffline,
      NdServerState.serviceStopped => s.serviceStopped,
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      NdNavProfile(
        name: name,
        role: role,
        serverLabel: label,
        serverOnline: server == NdServerState.online || server == NdServerState.connecting,
      ),
      if (server == NdServerState.serviceStopped && onStartService != null) ...[
        const SizedBox(height: 8),
        NdButton(
          label: s.startService,
          onPressed: onStartService,
          variant: NdButtonVariant.secondary,
          size: NdButtonSize.small,
          expand: true,
        ),
      ],
    ]);
  }
}

class NdRecentDevice {
  const NdRecentDevice({required this.id, required this.name, required this.status});
  final String id;
  final String name;
  final NdStatus status;
}

/// Main technician screen: this computer's ID and password, connect by ID,
/// recent devices.
class NdMainView extends StatefulWidget {
  const NdMainView({
    super.key,
    required this.myId,
    required this.password,
    required this.idController,
    required this.onConnect,
    required this.onTransferFiles,
    required this.recent,
    required this.onOpenRecent,
    this.onRefreshPassword,
    this.onOpenAddressBook,
    this.showThisComputer = true,
    this.showConnect = true,
    this.notices,
  });

  final String myId;

  /// null when one-time passwords are turned off (permanent password or
  /// click-to-approve only).
  final String? password;
  final VoidCallback? onRefreshPassword;
  final TextEditingController idController;
  final ValueChanged<String> onConnect;
  final ValueChanged<String> onTransferFiles;
  final List<NdRecentDevice> recent;
  final ValueChanged<String> onOpenRecent;
  final VoidCallback? onOpenAddressBook;
  final bool showThisComputer;
  final bool showConnect;

  /// Upstream notices (install, update, permissions), shown under the title.
  final Widget? notices;

  @override
  State<NdMainView> createState() => _NdMainViewState();
}

class _NdMainViewState extends State<NdMainView> {
  @override
  void initState() {
    super.initState();
    widget.idController.addListener(_changed);
  }

  @override
  void didUpdateWidget(covariant NdMainView old) {
    super.didUpdateWidget(old);
    if (old.idController != widget.idController) {
      old.idController.removeListener(_changed);
      widget.idController.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.idController.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  String get _rawId => ndRawId(widget.idController.text);

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    final cards = <Widget>[
      if (widget.showThisComputer) _thisComputer(context),
      if (widget.showConnect) _connectCard(context),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
          header: true,
          child: Text(s.navConnect, style: NdText.title.copyWith(color: c.ink)),
        ),
        if (widget.notices != null) ...[const SizedBox(height: 16), widget.notices!],
        const SizedBox(height: 32),
        LayoutBuilder(builder: (context, box) {
          if (cards.length == 2 && box.maxWidth >= 680) {
            return IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: cards[0]),
                const SizedBox(width: 16),
                Expanded(child: cards[1]),
              ]),
            );
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              cards[i],
            ],
          ]);
        }),
        if (widget.showConnect) ...[
          const SizedBox(height: 32),
          _recentHeader(context),
          const SizedBox(height: 16),
          _recentGrid(context),
        ],
      ]),
    );
  }

  Widget _thisComputer(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    return NdCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(
          header: true,
          child: Text(s.thisComputer, style: NdText.heading.copyWith(color: c.ink)),
        ),
        const SizedBox(height: 16),
        NdIdDisplay(id: widget.myId, label: s.yourId, copyLabel: s.copyId, copiedLabel: s.copied),
        const SizedBox(height: 16),
        if (widget.password != null)
          NdPasswordDisplay(
            password: widget.password!,
            label: s.oneTimePassword,
            showLabel: s.show,
            hideLabel: s.hide,
            refreshLabel: s.newPassword,
            onRefresh: widget.onRefreshPassword,
          ),
        const SizedBox(height: 16),
        Text(
          widget.password != null ? s.shareHint : s.passwordOff,
          style: NdText.caption.copyWith(color: c.muted),
        ),
      ]),
    );
  }

  Widget _connectCard(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    final raw = _rawId;
    final full = RegExp(r'^\d{9,}$').hasMatch(raw);
    final canConnect = raw.isNotEmpty;
    return NdCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(
          header: true,
          child: Text(s.connectTo, style: NdText.heading.copyWith(color: c.ink)),
        ),
        const SizedBox(height: 16),
        NdIdField(
          controller: widget.idController,
          label: s.remoteId,
          pasteLabel: s.paste,
          onSubmitted: (id) {
            if (id.isNotEmpty) widget.onConnect(id);
          },
        ),
        const SizedBox(height: 8),
        Text(
          full ? s.idHintFull : s.idHint,
          style: NdText.caption.copyWith(color: c.muted),
        ),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: [
          NdButton(
            label: s.connect,
            size: NdButtonSize.large,
            onPressed: canConnect ? () => widget.onConnect(raw) : null,
          ),
          NdButton(
            label: s.transferFiles,
            icon: Icons.folder_outlined,
            size: NdButtonSize.large,
            variant: NdButtonVariant.secondary,
            onPressed: canConnect ? () => widget.onTransferFiles(raw) : null,
          ),
        ]),
      ]),
    );
  }

  Widget _recentHeader(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    return Row(children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(s.recent, style: NdText.heading.copyWith(color: c.ink)),
        ),
      ),
      if (widget.onOpenAddressBook != null)
        NdButton(
          label: s.allAddressBook,
          variant: NdButtonVariant.ghost,
          size: NdButtonSize.small,
          onPressed: widget.onOpenAddressBook,
        ),
    ]);
  }

  Widget _recentGrid(BuildContext context) {
    final s = NdL.s;
    if (widget.recent.isEmpty) {
      return NdEmptyState(icon: Icons.history, text: s.noRecent);
    }
    return LayoutBuilder(builder: (context, box) {
      const gap = 16.0;
      final cols = ((box.maxWidth + gap) / (200 + gap)).floor().clamp(1, 6);
      final w = (box.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(spacing: gap, runSpacing: gap, children: [
        for (final d in widget.recent)
          SizedBox(
            width: w,
            child: NdRecentCard(device: d, onTap: () => widget.onOpenRecent(d.id)),
          ),
      ]);
    });
  }
}

/// Recent device: a stylised screen framed by status, name, ID and status.
class NdRecentCard extends StatelessWidget {
  const NdRecentCard({super.key, required this.device, required this.onTap});
  final NdRecentDevice device;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    final statusLabel = switch (device.status) {
      NdStatus.online => s.online,
      NdStatus.offline => s.offline,
      NdStatus.session => s.inSession,
    };
    final dot = switch (device.status) {
      NdStatus.online => c.brand,
      NdStatus.offline => c.muted,
      NdStatus.session => c.signal,
    };
    final frame = device.status == NdStatus.session ? c.signal : c.line;
    return NdPressable(
      onTap: onTap,
      semanticLabel: '${device.name}, ${ndFormatId(device.id)}, $statusLabel',
      builder: (context, states) {
        final hovered = states.contains(WidgetState.hovered);
        return ndWithFocusRing(
          focused: states.contains(WidgetState.focused),
          c: c,
          radius: 8,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.surfaceRaised,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: hovered ? c.brand : c.line),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Container(
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: frame, width: 2),
                  ),
                  child: LayoutBuilder(builder: (context, b) {
                    return Stack(children: [
                      Positioned(
                        left: b.maxWidth * 0.14,
                        top: b.maxHeight * 0.16,
                        width: b.maxWidth * 0.46,
                        height: 10,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                              color: c.line, borderRadius: BorderRadius.circular(4)),
                        ),
                      ),
                      Positioned(
                        left: b.maxWidth * 0.14,
                        top: b.maxHeight * 0.36,
                        width: b.maxWidth * 0.72,
                        height: b.maxHeight * 0.40,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.surfaceRaised,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: c.line),
                          ),
                        ),
                      ),
                    ]);
                  }),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                device.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(ndFormatId(device.id), style: NdText.data.copyWith(color: c.muted)),
              const SizedBox(height: 2),
              Row(children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(statusLabel, style: NdText.caption.copyWith(color: c.muted)),
                ),
              ]),
            ]),
          ),
        );
      },
    );
  }
}

/// A section page with the screen title, for content we still borrow from
/// upstream (the address book until step 4).
class NdSectionPage extends StatelessWidget {
  const NdSectionPage({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
          header: true,
          child: Text(title, style: NdText.title.copyWith(color: c.ink)),
        ),
        const SizedBox(height: 24),
        Expanded(child: child),
      ]),
    );
  }
}
