import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';

/// Technician's session bar: device, link quality, time, mode, chat, files,
/// Ctrl+Alt+Del, the rest of the menus under "More", and "End session".
class NdSessionBar extends StatelessWidget {
  const NdSessionBar({
    super.key,
    required this.name,
    required this.peerId,
    required this.since,
    required this.viewOnly,
    required this.onEnd,
    this.client,
    this.latency,
    this.direct,
    this.resolution,
    this.onViewOnlyChanged,
    this.onChat,
    this.onFiles,
    this.onCtrlAltDel,
    this.more,
    this.moreOpen = false,
    this.onToggleMore,
  });

  final String name;
  final String peerId;
  final String? client;
  final String? latency;
  final bool? direct;
  final String? resolution;
  final DateTime since;
  final bool viewOnly;

  /// null when the person at the computer did not allow control.
  final ValueChanged<bool>? onViewOnlyChanged;
  final VoidCallback? onChat;
  final VoidCallback? onFiles;
  final VoidCallback? onCtrlAltDel;
  final VoidCallback onEnd;

  /// The upstream menus (displays, quality, keyboard, recording...).
  final Widget? more;
  final bool moreOpen;
  final VoidCallback? onToggleMore;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    final link = [
      if (latency != null && latency!.isNotEmpty) latency!,
      if (direct != null) direct! ? s.direct : s.relay,
      if (resolution != null) resolution!,
    ].join(' · ');
    final idLine = [
      ndFormatId(peerId),
      if (client != null && client!.isNotEmpty) client!,
    ].join(' · ');
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.line),
          boxShadow: [
            BoxShadow(color: c.ink.withAlpha(0x14), blurRadius: 16, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            idLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NdText.data.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (link.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: c.brandTint,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: direct == false ? c.signal : c.brand,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(link, style: NdText.data.copyWith(color: c.ink)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    NdElapsed(since: since, label: s.sessionTime),
                    const SizedBox(width: 16),
                    Semantics(
                      label: s.modeLabel,
                      container: true,
                      child: Opacity(
                        opacity: onViewOnlyChanged == null ? 0.5 : 1,
                        child: IgnorePointer(
                          ignoring: onViewOnlyChanged == null,
                          child: NdSegmented<bool>(
                            segments: [
                              NdSegment(false, s.modeControl),
                              NdSegment(true, s.modeView),
                            ],
                            value: viewOnly,
                            onChanged: (v) => onViewOnlyChanged?.call(v),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (onChat != null) ...[
                      NdButton(
                        label: s.chat,
                        icon: Icons.chat_bubble_outline,
                        variant: NdButtonVariant.secondary,
                        size: NdButtonSize.small,
                        onPressed: onChat,
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (onFiles != null) ...[
                      NdButton(
                        label: s.files,
                        icon: Icons.folder_outlined,
                        variant: NdButtonVariant.secondary,
                        size: NdButtonSize.small,
                        onPressed: onFiles,
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (onCtrlAltDel != null) ...[
                      NdButton(
                        label: 'Ctrl+Alt+Del',
                        variant: NdButtonVariant.secondary,
                        size: NdButtonSize.small,
                        onPressed: onCtrlAltDel,
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (more != null && onToggleMore != null) ...[
                      Semantics(
                        expanded: moreOpen,
                        child: NdButton(
                          label: s.more,
                          icon: moreOpen ? Icons.chevron_left : Icons.more_horiz,
                          variant: NdButtonVariant.ghost,
                          size: NdButtonSize.small,
                          onPressed: onToggleMore,
                        ),
                      ),
                      if (moreOpen) ...[const SizedBox(width: 4), more!],
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            // Always visible, however narrow the window: the rest scrolls.
            NdButton(
              label: s.endSession,
              variant: NdButtonVariant.danger,
              size: NdButtonSize.small,
              onPressed: onEnd,
            ),
          ],
        ),
      ),
    );
  }
}

/// Plain elapsed time, ticking every second (mono, muted).
class NdElapsed extends StatefulWidget {
  const NdElapsed({super.key, required this.since, this.label});
  final DateTime since;
  final String? label;

  @override
  State<NdElapsed> createState() => _NdElapsedState();
}

class _NdElapsedState extends State<NdElapsed> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final d = DateTime.now().difference(widget.since);
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(h > 0 ? 2 : 1, '0');
    final sec = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final text = h > 0 ? '$h:$m:$sec' : '$m:$sec';
    return Semantics(
      label: widget.label == null ? text : '${widget.label} $text',
      excludeSemantics: true,
      child: Text(text, style: NdText.data.copyWith(color: c.muted)),
    );
  }
}
