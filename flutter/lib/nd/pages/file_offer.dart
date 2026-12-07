import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';

/// Where the technician is with a file the client offered.
enum NdOfferStage { ask, loading, done, failed }

/// The technician's card when the client sends a file: accept or decline,
/// then progress, then where it was saved. Phone and desktop alike.
class NdFileOfferCard extends StatelessWidget {
  const NdFileOfferCard({
    super.key,
    required this.person,
    required this.fileName,
    required this.size,
    required this.device,
    required this.stage,
    this.progress = 0,
    this.savedTo,
    this.onAccept,
    this.onDecline,
    this.onCancel,
    this.onClose,
    this.onOpenFolder,
  });

  final String person;
  final String fileName;
  final String size;
  final String device;
  final NdOfferStage stage;
  final double progress;
  final String? savedTo;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onCancel;
  final VoidCallback? onClose;
  final VoidCallback? onOpenFolder;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final title = switch (stage) {
      NdOfferStage.ask => NdStrings.fill(mo.offerTitle, {'name': person}),
      NdOfferStage.loading => mo.offerLoading,
      NdOfferStage.done => mo.offerDone,
      NdOfferStage.failed => mo.offerFailed,
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Material(
        color: c.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(title, style: NdText.heading.copyWith(color: c.ink)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                NdFileBadge(name: fileName),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(NdStrings.fill(mo.offerFrom, {'size': size, 'device': device}),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: NdText.caption.copyWith(color: c.muted)),
                  ]),
                ),
              ]),
            ),
            if (stage == NdOfferStage.ask) ...[
              const SizedBox(height: 12),
              Text(mo.offerAskHint, style: NdText.caption.copyWith(color: c.muted)),
            ],
            if (stage == NdOfferStage.loading) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: progress.clamp(0.0, 1.0)),
                  duration: const Duration(milliseconds: 250),
                  curve: NdMotion.enter,
                  builder: (context, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 6,
                    backgroundColor: c.lineSoft,
                    valueColor: AlwaysStoppedAnimation(c.brand),
                    semanticsLabel: mo.offerLoading,
                  ),
                ),
              ),
            ],
            if (stage == NdOfferStage.done && savedTo != null) ...[
              const SizedBox(height: 12),
              Text(savedTo!, style: NdText.caption.copyWith(color: c.muted)),
            ],
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: switch (stage) {
                NdOfferStage.ask => [
                    NdButton(label: mo.offerDecline, variant: NdButtonVariant.secondary, onPressed: onDecline),
                    NdButton(label: mo.offerAccept, icon: Icons.download_rounded, onPressed: onAccept),
                  ],
                NdOfferStage.loading => [
                    NdButton(label: mo.offerCancel, variant: NdButtonVariant.secondary, onPressed: onCancel),
                  ],
                NdOfferStage.done => [
                    if (onOpenFolder != null)
                      NdButton(
                        label: mo.offerOpenFolder,
                        icon: Icons.folder_open_outlined,
                        variant: NdButtonVariant.secondary,
                        onPressed: onOpenFolder,
                      ),
                    NdButton(label: mo.offerBack, onPressed: onClose),
                  ],
                NdOfferStage.failed => [
                    NdButton(label: mo.offerBack, onPressed: onClose),
                  ],
              },
            ),
          ]),
        ),
      ),
    );
  }
}

/// A file's type as a small page with its extension.
class NdFileBadge extends StatelessWidget {
  const NdFileBadge({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final dot = name.lastIndexOf('.');
    var ext = dot > 0 && dot < name.length - 1 ? name.substring(dot + 1).toUpperCase() : '';
    if (ext.length > 4) ext = ext.substring(0, 4);
    return ExcludeSemantics(
      child: Container(
        width: 38,
        height: 44,
        padding: const EdgeInsets.only(bottom: 6),
        alignment: Alignment.bottomCenter,
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: c.line),
        ),
        child: ext.isEmpty
            ? Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Icon(Icons.insert_drive_file_outlined, size: 18, color: c.muted),
              )
            : Text(ext, style: NdText.data.copyWith(fontSize: 10, height: 12 / 10, color: c.muted)),
      ),
    );
  }
}

/// Where a file the client sent stands.
enum NdSendStage { waiting, running, done, declined, failed }

/// A file the client sent to the technician.
class NdOutgoingFile {
  const NdOutgoingFile({required this.name, required this.stage, this.progress = 0});
  final String name;
  final NdSendStage stage;
  final double progress;
}

/// The client's line about a file sent to the technician, above the chat.
class NdOutgoingFileCard extends StatelessWidget {
  const NdOutgoingFileCard({
    super.key,
    required this.name,
    required this.stage,
    this.progress = 0,
    this.onHide,
  });

  final String name;
  final NdSendStage stage;
  final double progress;
  final VoidCallback? onHide;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final percent = '${(progress.clamp(0.0, 1.0) * 100).round()}%';
    final status = switch (stage) {
      NdSendStage.waiting => mo.sendWaiting,
      NdSendStage.running => NdStrings.fill(mo.sendRunning, {'percent': percent}),
      NdSendStage.done => mo.sendDone,
      NdSendStage.declined => mo.sendDeclined,
      NdSendStage.failed => mo.sendFailed,
    };
    final bad = stage == NdSendStage.declined || stage == NdSendStage.failed;
    final finished = stage == NdSendStage.done || bad;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.line),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          NdFileBadge(name: name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Semantics(
                liveRegion: true,
                child: Row(children: [
                  if (stage == NdSendStage.done) ...[
                    Icon(Icons.check_circle_rounded, size: 14, color: c.brand),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(status,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: NdText.caption.copyWith(color: bad ? c.danger : c.muted)),
                  ),
                ]),
              ),
            ]),
          ),
          if (finished && onHide != null)
            IconButton(
              onPressed: onHide,
              tooltip: mo.sendHide,
              icon: Icon(Icons.close_rounded, size: 20, color: c.muted),
            )
          else
            const SizedBox(width: 6),
        ]),
        if (stage == NdSendStage.running) ...[
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: progress.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 250),
                curve: NdMotion.enter,
                builder: (context, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  backgroundColor: c.lineSoft,
                  valueColor: AlwaysStoppedAnimation(c.brand),
                  semanticsLabel: name,
                ),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}
