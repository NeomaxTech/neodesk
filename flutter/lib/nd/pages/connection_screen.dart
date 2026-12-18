import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'file_offer.dart' show NdOutgoingFile, NdOutgoingFileCard;

enum NdConnState { incoming, active, ended }

/// Permissions the person at the computer grants, in display order. Index 0
/// (see the screen) is always on.
enum NdPerm { screen, control, clipboard, files, restart }

List<NdPermission> ndPermissionItems() {
  final s = NdL.s;
  return [
    NdPermission(title: s.permScreen, hint: s.permScreenNote, icon: Icons.desktop_windows_outlined, required: true),
    NdPermission(title: s.permControl, icon: Icons.mouse_outlined),
    NdPermission(title: s.permClipboard, icon: Icons.content_paste_outlined),
    NdPermission(title: s.permFiles, hint: s.permFilesNote, icon: Icons.folder_outlined),
    NdPermission(title: s.permRestart, hint: s.permRestartNote, icon: Icons.restart_alt),
  ];
}

String ndPermShort(NdPerm p) {
  final s = NdL.s;
  return switch (p) {
    NdPerm.screen => s.shortScreen,
    NdPerm.control => s.shortControl,
    NdPerm.clipboard => s.shortClipboard,
    NdPerm.files => s.shortFiles,
    NdPerm.restart => s.shortRestart,
  };
}

String ndInitials(String name) {
  final parts = name.trim().split(RegExp(r'[\s._@-]+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  final first = parts.first.characters.first;
  final second = parts.length > 1 ? parts[1].characters.first : '';
  return (first + second).toUpperCase();
}

/// The person at the computer: incoming request, session in progress, ended.
/// Sized for the small connection window (about 420 px wide).
class NdConnectionView extends StatelessWidget {
  const NdConnectionView({
    super.key,
    required this.state,
    required this.name,
    required this.peerId,
    required this.permissions,
    required this.onPermissionChanged,
    this.kindLabel,
    this.showPermissions = true,
    this.trust,
    this.since,
    this.paused = false,
    this.events = const [],
    this.unreadChat = 0,
    this.onAllow,
    this.onReject,
    this.onChat,
    this.onTogglePause,
    this.onEnd,
    this.onClose,
    this.onSendFile,
    this.outgoing,
    this.onHideOutgoing,
  });

  final NdConnState state;
  final String name;
  final String peerId;

  /// One value per [NdPerm], in enum order.
  final List<bool> permissions;
  final void Function(NdPerm perm, bool value) onPermissionChanged;

  /// What kind of connection this is, when it is not a regular remote
  /// session (file transfer, camera, terminal).
  final String? kindLabel;

  /// Regular remote sessions grant permissions; the other kinds do not.
  final bool showPermissions;

  /// Company check card (NdTrustCard) once /api/nd/connection-check exists.
  final Widget? trust;
  final DateTime? since;
  final bool paused;
  final List<NdEvent> events;
  final int unreadChat;
  final VoidCallback? onAllow;
  final VoidCallback? onReject;
  final VoidCallback? onChat;
  final VoidCallback? onTogglePause;
  final VoidCallback? onEnd;
  final VoidCallback? onClose;

  /// Sends a file the person picks to the technician; null hides the button.
  final VoidCallback? onSendFile;

  /// The last file sent to the technician and where it stands.
  final NdOutgoingFile? outgoing;
  final VoidCallback? onHideOutgoing;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return ColoredBox(
      color: c.surface,
      child: switch (state) {
        NdConnState.incoming => _incoming(context),
        NdConnState.active => _active(context),
        NdConnState.ended => _ended(context),
      },
    );
  }

  Widget _brand(BuildContext context) {
    final c = NdColors.of(context);
    return Row(children: [
      const NdLogo(size: 24),
      const SizedBox(width: 10),
      Text('NeoDesk', style: NdText.label.copyWith(color: c.muted)),
    ]);
  }

  Widget _who(BuildContext context, {Widget? trailing}) {
    final c = NdColors.of(context);
    final s = NdL.s;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.line),
      ),
      child: Row(children: [
        ExcludeSemantics(
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.brandTint, shape: BoxShape.circle),
            child: Text(ndInitials(name),
                style: NdText.heading.copyWith(color: c.brand, fontFamily: NdFonts.display)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
            Text(
              NdStrings.fill(s.fromComputer, {'id': ndFormatId(peerId).replaceAll(' ', '\u00A0')}),
              style: NdText.caption.copyWith(color: c.muted),
            ),
            if (kindLabel != null) ...[
              const SizedBox(height: 4),
              Text(kindLabel!,
                  style: NdText.caption.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
            ],
          ]),
        ),
        if (trailing != null) trailing,
      ]),
    );
  }

  Widget _warning(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.danger),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(Icons.warning_amber_rounded, size: 20, color: c.danger),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: '${s.scamWarnTitle} ', style: const TextStyle(fontWeight: FontWeight.w600)),
              TextSpan(text: s.scamWarnBody),
            ]),
            style: NdText.body.copyWith(color: c.ink, fontSize: 14, height: 20 / 14),
          ),
        ),
      ]),
    );
  }

  Widget _permissions(BuildContext context, String title) {
    final s = NdL.s;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      NdLabel(title),
      const SizedBox(height: 10),
      NdPermissionList(
        items: ndPermissionItems(),
        values: [for (var i = 0; i < NdPerm.values.length; i++) i == 0 || permissions[i]],
        requiredLabel: s.required_,
        onChanged: (i, v) => onPermissionChanged(NdPerm.values[i], v),
      ),
    ]);
  }

  Widget _incoming(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _brand(context),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(s.incomingTitle,
                  style: NdText.title.copyWith(color: c.ink, fontSize: 22, height: 28 / 22)),
            ),
            const SizedBox(height: 20),
            _who(context),
            if (trust != null) ...[const SizedBox(height: 12), trust!],
            const SizedBox(height: 16),
            _warning(context),
            if (showPermissions) ...[
              const SizedBox(height: 20),
              _permissions(context, s.whatToAllow),
            ],
          ]),
        ),
      ),
      _actionBar(context, [
        Expanded(
          child: NdButton(
            label: s.reject,
            variant: NdButtonVariant.secondary,
            size: NdButtonSize.large,
            expand: true,
            onPressed: onReject,
          ),
        ),
        // With password-only approval the request is answered by the
        // password; the person here can only decline.
        if (onAllow != null) ...[
          const SizedBox(width: 8),
          Expanded(
            child: NdButton(
              label: s.allow,
              size: NdButtonSize.large,
              expand: true,
              onPressed: onAllow,
            ),
          ),
        ],
      ]),
    ]);
  }

  Widget _actionBar(BuildContext context, List<Widget> children) {
    final c = NdColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(children: children),
    );
  }

  Widget _active(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    final dot = paused ? c.muted : c.signal;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          border: Border(
            top: BorderSide(color: dot, width: 4),
            bottom: BorderSide(color: c.line),
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(paused ? s.sessionPaused : s.sessionActive,
                    style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
              ),
            ),
            if (since != null) NdSessionTimer(since: since, semanticPrefix: s.sessionTime),
          ]),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Text('$name · ${ndFormatId(peerId)}',
                style: NdText.caption.copyWith(color: c.muted)),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [
            NdButton(
              label: unreadChat > 0 ? '${s.chat} · $unreadChat' : s.chat,
              variant: NdButtonVariant.secondary,
              size: NdButtonSize.small,
              onPressed: onChat,
            ),
            if (onSendFile != null)
              NdButton(
                label: NdL.mo.sendFile,
                icon: Icons.attach_file_rounded,
                variant: NdButtonVariant.secondary,
                size: NdButtonSize.small,
                onPressed: onSendFile,
              ),
            if (showPermissions && onTogglePause != null)
              NdButton(
                label: paused ? s.returnControl : s.takeControl,
                variant: NdButtonVariant.secondary,
                size: NdButtonSize.small,
                onPressed: onTogglePause,
              ),
            NdButton(
              label: s.end,
              variant: NdButtonVariant.danger,
              size: NdButtonSize.small,
              onPressed: onEnd,
            ),
          ]),
        ]),
      ),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AnimatedSize(
              duration: NdMotion.enterDuration,
              curve: NdMotion.enter,
              alignment: Alignment.topCenter,
              child: outgoing == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: NdOutgoingFileCard(
                        name: outgoing!.name,
                        stage: outgoing!.stage,
                        progress: outgoing!.progress,
                        onHide: onHideOutgoing,
                      ),
                    ),
            ),
            Semantics(
              header: true,
              child: Text(s.whatsHappening,
                  style: NdText.heading.copyWith(color: c.ink, fontSize: 16, height: 22 / 16)),
            ),
            const SizedBox(height: 4),
            NdEventLog(events: events),
            if (showPermissions) ...[
              const SizedBox(height: 16),
              _permissions(context, s.allowedNow),
            ],
          ]),
        ),
      ),
    ]);
  }

  Widget _ended(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _brand(context),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(s.sessionEnded,
                  style: NdText.title.copyWith(color: c.ink, fontSize: 22, height: 28 / 22)),
            ),
            const SizedBox(height: 16),
            _who(context),
            if (events.isNotEmpty) ...[
              const SizedBox(height: 16),
              // The session is over: requests in the log can no longer be answered.
              NdEventLog(events: [
                for (final e in events) NdEvent(time: e.time, text: e.text, detail: e.detail),
              ]),
            ],
          ]),
        ),
      ),
      _actionBar(context, [
        Expanded(
          child: NdButton(
            label: s.close,
            variant: NdButtonVariant.secondary,
            size: NdButtonSize.large,
            expand: true,
            onPressed: onClose,
          ),
        ),
      ]),
    ]);
  }
}
