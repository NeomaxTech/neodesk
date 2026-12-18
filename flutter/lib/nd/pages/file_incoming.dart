import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'file_offer.dart' show NdFileBadge;

/// Where the client is with a file the technician sends.
enum NdIncomingStage { ask, loading, done, declined, cancelled, failed, gone }

const _appExtensions = {
  'apk', 'apks', 'xapk', 'aab', // Android
  'exe', 'msi', 'msix', 'appx', 'bat', 'cmd', 'com', 'scr', 'ps1', 'vbs', 'js', 'jse', 'wsf', 'hta',
  'jar', 'lnk', 'reg', 'cpl', // Windows
};

/// Files that install or run as programs; the client gets a warning before
/// accepting and no button that opens them.
bool ndIsAppFile(String name) {
  final dot = name.lastIndexOf('.');
  return dot >= 0 && _appExtensions.contains(name.substring(dot + 1).toLowerCase());
}

/// The client's full screen when the technician sends a file: what it is,
/// accept or decline, then progress and the result.
class NdIncomingFileView extends StatelessWidget {
  const NdIncomingFileView({
    super.key,
    required this.person,
    required this.name,
    required this.size,
    required this.folder,
    required this.stage,
    this.count = 1,
    this.progress = 0,
    this.progressText = '',
    this.onAccept,
    this.onDecline,
    this.onCancel,
    this.onClose,
    this.onOpen,
    this.openLabel,
    this.desktop = false,
  });

  final String person;
  final String name;
  final String size;
  final String folder;
  final int count;
  final NdIncomingStage stage;
  final double progress;
  final String progressText;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onCancel;
  final VoidCallback? onClose;

  /// Opens the received file in another app; null hides the button.
  final VoidCallback? onOpen;
  final String? openLabel;

  /// A computer rather than a phone: texts about the file differ.
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final reduced = NdMotion.reduced(context);
    return Material(
      color: c.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Banner(text: NdStrings.fill(NdL.mo.inBanner, {'name': person})),
            const SizedBox(height: 18),
            Expanded(
              child: AnimatedSwitcher(
                duration: NdMotion.enterDuration,
                switchInCurve: NdMotion.enter,
                switchOutCurve: NdMotion.enter,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: reduced
                      ? child
                      : ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(a), child: child),
                ),
                child: KeyedSubtree(key: ValueKey(stage), child: _body(context)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) => switch (stage) {
        NdIncomingStage.ask => _ask(context),
        NdIncomingStage.loading => _loading(context),
        NdIncomingStage.done => _done(context),
        NdIncomingStage.declined => _result(context, NdL.mo.inDeclined, NdL.mo.inDeclinedText),
        NdIncomingStage.cancelled => _result(context, NdL.mo.inCancelled, NdL.mo.inCancelledText),
        NdIncomingStage.failed => _result(context, NdL.mo.inFailed, NdL.mo.inFailedText),
        NdIncomingStage.gone => _result(context, NdL.mo.inGone, NdL.mo.inGoneText),
      };

  Widget _title(BuildContext context, String text) {
    final c = NdColors.of(context);
    return Semantics(
      header: true,
      liveRegion: true,
      child: Text(text, style: NdText.title.copyWith(fontSize: 24, height: 30 / 24, color: c.ink)),
    );
  }

  Widget _ask(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final risky = ndIsAppFile(name);
    final meta = count > 1 ? NdStrings.fill(mo.inMany, {'n': '$count', 'size': size}) : size;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: ListView(padding: EdgeInsets.zero, children: [
          _title(context, mo.inTitle),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.surfaceRaised,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.line),
            ),
            child: Row(children: [
              NdFileBadge(name: name),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(meta, style: NdText.caption.copyWith(color: c.muted)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          Text(mo.inAskHint, style: NdText.body.copyWith(color: c.ink)),
          if (risky) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: BoxDecoration(
                color: c.surfaceRaised,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.danger),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(Icons.warning_amber_rounded, size: 20, color: c.danger),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(mo.inWarnApp, style: NdText.caption.copyWith(color: c.ink))),
              ]),
            ),
          ],
          const SizedBox(height: 18),
          Text(NdStrings.fill(mo.inSaveNote, {'folder': folder}),
              style: NdText.caption.copyWith(color: c.muted)),
          const SizedBox(height: 16),
        ]),
      ),
      Row(children: [
        Expanded(
          child: NdButton(
            label: mo.inDecline,
            variant: NdButtonVariant.secondary,
            size: NdButtonSize.large,
            expand: true,
            onPressed: onDecline,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: NdButton(label: mo.inAccept, size: NdButtonSize.large, expand: true, onPressed: onAccept),
        ),
      ]),
    ]);
  }

  /// Status in the middle, the button at the bottom where the thumb is,
  /// like the question screen before it.
  Widget _pinned(List<Widget> content, Widget actions) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: content,
        ),
      ),
      const SizedBox(height: 16),
      actions,
    ]);
  }

  Widget _loading(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    return _pinned([
      _title(context, mo.inLoading),
      const SizedBox(height: 14),
      Text(name, style: NdText.body.copyWith(color: c.ink)),
      const SizedBox(height: 14),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: progress.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 250),
          curve: NdMotion.enter,
          builder: (context, v, _) => LinearProgressIndicator(
            value: v,
            minHeight: 8,
            backgroundColor: c.lineSoft,
            valueColor: AlwaysStoppedAnimation(c.brand),
            semanticsLabel: mo.inLoading,
          ),
        ),
      ),
      if (progressText.isNotEmpty) ...[
        const SizedBox(height: 14),
        Text(progressText, style: NdText.caption.copyWith(color: c.muted)),
      ],
    ], NdButton(
      label: mo.inCancel,
      variant: NdButtonVariant.secondary,
      size: NdButtonSize.large,
      expand: true,
      onPressed: onCancel,
    ));
  }

  Widget _done(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    return _pinned([
      Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: c.brandTint, shape: BoxShape.circle),
          child: Icon(Icons.check_rounded, size: 28, color: c.brand),
        ),
      ),
      const SizedBox(height: 14),
      _title(context, mo.inDone),
      const SizedBox(height: 14),
      Text('$name · $folder', style: NdText.body.copyWith(color: c.ink)),
      const SizedBox(height: 14),
      Text(
          ndIsAppFile(name)
              ? NdStrings.fill(desktop ? mo.inDoneAppPc : mo.inDoneApp, {'folder': folder})
              : (desktop ? mo.inDoneHintPc : mo.inDoneHint),
          style: NdText.caption.copyWith(color: c.muted)),
    ], onOpen == null
        ? NdButton(label: mo.inBack, size: NdButtonSize.large, expand: true, onPressed: onClose)
        : Row(children: [
          Expanded(
            child: NdButton(
              label: mo.inBack,
              variant: NdButtonVariant.secondary,
              size: NdButtonSize.large,
              expand: true,
              onPressed: onClose,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: NdButton(
              label: openLabel ?? mo.inOpen,
              icon: desktop ? Icons.folder_open_outlined : Icons.open_in_new_rounded,
              size: NdButtonSize.large,
              expand: true,
              onPressed: onOpen,
            ),
          ),
        ]));
  }

  Widget _result(BuildContext context, String title, String text) {
    final c = NdColors.of(context);
    return _pinned([
      _title(context, title),
      const SizedBox(height: 14),
      Text(text, style: NdText.body.copyWith(color: c.ink)),
    ], NdButton(label: NdL.mo.inBack, size: NdButtonSize.large, expand: true, onPressed: onClose));
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: c.signal.withAlpha(0x1F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.signal),
      ),
      child: Row(children: [
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: c.signal,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: c.signal.withAlpha(0x55), spreadRadius: 4)],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              maxLines: 2, overflow: TextOverflow.ellipsis, style: NdText.caption.copyWith(color: c.ink)),
        ),
      ]),
    );
  }
}
