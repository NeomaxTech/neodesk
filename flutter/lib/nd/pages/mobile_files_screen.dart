import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'mobile_shell.dart';

enum NdFilesTab { pc, queue }

class NdCrumb {
  const NdCrumb(this.label, {this.onTap});
  final String label;

  /// Null on the current folder.
  final VoidCallback? onTap;
}

class NdFileRow {
  const NdFileRow({
    required this.name,
    required this.meta,
    required this.folder,
    this.selected = false,
  });

  final String name;
  final String meta;

  /// A folder or a drive: tapping opens it. Files are ticked instead.
  final bool folder;
  final bool selected;
}

enum NdTransferState { queued, running, done, failed, canceled }

class NdTransferRow {
  const NdTransferRow({
    required this.name,
    required this.toPhone,
    required this.meta,
    required this.state,
    this.progress = 0,
  });

  final String name;

  /// Computer to phone; false is phone to computer.
  final bool toPhone;
  final String meta;
  final NdTransferState state;

  /// 0..1 while running.
  final double progress;
}

/// The technician's files on the phone: the computer's folders with ticks,
/// download and upload, and the transfer queue.
class NdMobileFilesView extends StatelessWidget {
  const NdMobileFilesView({
    super.key,
    required this.peer,
    required this.tab,
    required this.onTab,
    required this.crumbs,
    required this.entries,
    required this.onEntry,
    required this.queue,
    required this.onCancel,
    required this.onClose,
    this.onToScreen,
    this.loading = false,
    this.onRefresh,
    this.selected = 0,
    this.onDownload,
    this.onClearSelection,
    this.onUpload,
    this.uploading = false,
    this.onClearDone,
    this.saveFolder,
    this.saveNote,
    this.onChangeFolder,
  });

  /// The device, as the chip in the header shows it.
  final String peer;
  final NdFilesTab tab;
  final ValueChanged<NdFilesTab> onTab;
  final List<NdCrumb> crumbs;
  final List<NdFileRow> entries;
  final ValueChanged<int> onEntry;
  final bool loading;
  final VoidCallback? onRefresh;
  final int selected;
  final VoidCallback? onDownload;
  final VoidCallback? onClearSelection;

  /// Null until the computer's folder is open.
  final VoidCallback? onUpload;
  final bool uploading;
  final List<NdTransferRow> queue;
  final ValueChanged<int> onCancel;
  final VoidCallback? onClearDone;

  /// Folder name on the phone downloads go to; null until chosen.
  final String? saveFolder;

  /// Where downloads go, when the platform fixes it (the iPhone).
  final String? saveNote;
  final VoidCallback? onChangeFolder;
  final VoidCallback? onToScreen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final active = queue.where((q) => q.state == NdTransferState.running || q.state == NdTransferState.queued).length;
    return Material(
      color: c.surface,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          decoration: BoxDecoration(
            color: c.surfaceRaised,
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  if (onToScreen != null)
                    _LinkButton(label: mo.filesToScreen, icon: Icons.chevron_left, onTap: onToScreen!)
                  else
                    const SizedBox(width: 8),
                  const SizedBox(width: 4),
                  Expanded(child: Align(alignment: Alignment.centerRight, child: _PeerChip(peer))),
                  const SizedBox(width: 4),
                  NdIconButton(
                    icon: Icons.close_rounded,
                    semanticLabel: mo.filesClose,
                    bordered: false,
                    onPressed: onClose,
                  ),
                ]),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 8, 10),
                  child: Semantics(
                    header: true,
                    child: Text(mo.filesTitle,
                        style: NdText.title.copyWith(fontSize: 24, height: 30 / 24, color: c.ink)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Semantics(
                    label: mo.filesSection,
                    child: _Tabs(
                      tab: tab,
                      onTab: onTab,
                      queueLabel: active > 0 ? '${mo.filesTabQueue} · $active' : mo.filesTabQueue,
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: NdMotion.enterDuration,
            switchInCurve: NdMotion.enter,
            switchOutCurve: NdMotion.enter,
            transitionBuilder: (child, a) => FadeTransition(opacity: a, child: child),
            child: tab == NdFilesTab.pc ? _pc(context, c, mo) : _queue(context, c, mo),
          ),
        ),
      ]),
    );
  }

  Widget _pc(BuildContext context, NdColors c, NdMobileStrings mo) {
    return Column(key: const ValueKey('pc'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: Row(children: [
          Expanded(child: _Crumbs(crumbs: crumbs, label: mo.filesCrumbs)),
          if (onRefresh != null)
            NdIconButton(icon: Icons.refresh_rounded, semanticLabel: mo.filesRefresh, bordered: false, onPressed: onRefresh),
        ]),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: NdMobileCard(
            child: loading && entries.isEmpty
                ? _Note(text: mo.filesLoading, spinner: true)
                : entries.isEmpty
                    ? _Note(text: mo.filesEmpty)
                    : ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: entries.length,
                        itemBuilder: (context, i) => _EntryTile(
                          row: entries[i],
                          last: i == entries.length - 1,
                          onTap: () => onEntry(i),
                        ),
                      ),
          ),
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AnimatedSize(
              duration: NdMotion.enterDuration,
              curve: NdMotion.enter,
              alignment: Alignment.bottomCenter,
              child: selected == 0
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(children: [
                        Expanded(
                          child: NdButton(
                            label: selected == 1
                                ? mo.filesDownload
                                : NdStrings.fill(mo.filesDownloadN, {'n': '$selected'}),
                            icon: Icons.download_rounded,
                            size: NdButtonSize.large,
                            expand: true,
                            onPressed: onDownload,
                          ),
                        ),
                        if (onClearSelection != null) ...[
                          const SizedBox(width: 8),
                          NdIconButton(
                            icon: Icons.close_rounded,
                            semanticLabel: mo.filesClearSel,
                            size: 48,
                            onPressed: onClearSelection,
                          ),
                        ],
                      ]),
                    ),
            ),
            NdButton(
              label: uploading ? mo.filesUploading : mo.filesUpload,
              icon: Icons.upload_rounded,
              variant: NdButtonVariant.secondary,
              size: NdButtonSize.large,
              expand: true,
              onPressed: uploading ? null : onUpload,
            ),
          ]),
        ),
      ),
    ]);
  }

  Widget _queue(BuildContext context, NdColors c, NdMobileStrings mo) {
    final finished = queue.any((q) => q.state != NdTransferState.running && q.state != NdTransferState.queued);
    return SafeArea(
      key: const ValueKey('queue'),
      top: false,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
        if (queue.isEmpty)
          NdMobileCard(child: _Note(text: mo.filesQueueEmpty))
        else
          NdMobileCard(
            child: Column(children: [
              for (var i = 0; i < queue.length; i++)
                _TransferTile(row: queue[i], last: i == queue.length - 1, onCancel: () => onCancel(i)),
            ]),
          ),
        if (finished && onClearDone != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: NdButton(
              label: mo.filesClearDone,
              variant: NdButtonVariant.ghost,
              size: NdButtonSize.small,
              onPressed: onClearDone,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            saveNote ??
                (saveFolder == null ? mo.filesSaveNoteNone : NdStrings.fill(mo.filesSaveNote, {'folder': saveFolder!})),
            style: NdText.caption.copyWith(color: c.muted),
          ),
        ),
        if (saveFolder != null && onChangeFolder != null) ...[
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: NdButton(
              label: mo.filesChangeFolder,
              variant: NdButtonVariant.ghost,
              size: NdButtonSize.small,
              onPressed: onChangeFolder,
            ),
          ),
        ],
      ]),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: NdPressable(
        onTap: onTap,
        builder: (context, _) => SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 22, color: c.brand),
              const SizedBox(width: 2),
              Text(label, style: NdText.body.copyWith(color: c.brand, fontWeight: FontWeight.w500)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _PeerChip extends StatelessWidget {
  const _PeerChip(this.name);
  final String name;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.signal.withAlpha(0x1F),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.signal.withAlpha(0x66)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: c.signal, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NdText.caption.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.tab, required this.onTab, required this.queueLabel});
  final NdFilesTab tab;
  final ValueChanged<NdFilesTab> onTab;
  final String queueLabel;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    Widget one(NdFilesTab value, String label) {
      final on = value == tab;
      return Expanded(
        child: Semantics(
          selected: on,
          inMutuallyExclusiveGroup: true,
          button: true,
          label: label,
          excludeSemantics: true,
          child: NdPressable(
            onTap: () => onTab(value),
            scale: false,
            builder: (context, _) => AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 38,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: on ? c.surfaceRaised : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                boxShadow: on ? const [BoxShadow(color: Color(0x1F000000), blurRadius: 2, offset: Offset(0, 1))] : null,
              ),
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NdText.body.copyWith(
                    fontSize: 14,
                    color: on ? c.ink : c.muted,
                    fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                  )),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: c.lineSoft, borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        one(NdFilesTab.pc, NdL.mo.filesTabPc),
        const SizedBox(width: 4),
        one(NdFilesTab.queue, queueLabel),
      ]),
    );
  }
}

class _Crumbs extends StatefulWidget {
  const _Crumbs({required this.crumbs, required this.label});
  final List<NdCrumb> crumbs;
  final String label;

  @override
  State<_Crumbs> createState() => _CrumbsState();
}

class _CrumbsState extends State<_Crumbs> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(covariant _Crumbs old) {
    super.didUpdateWidget(old);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final crumbs = widget.crumbs;
    return Semantics(
      label: widget.label,
      container: true,
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (var i = 0; i < crumbs.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text('/', style: NdText.caption.copyWith(color: c.muted)),
              ),
            _Crumb(crumb: crumbs[i], current: i == crumbs.length - 1),
          ],
        ]),
      ),
    );
  }
}

class _Crumb extends StatelessWidget {
  const _Crumb({required this.crumb, required this.current});
  final NdCrumb crumb;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final label = Text(crumb.label,
        style: NdText.caption.copyWith(
          color: current || crumb.onTap != null ? c.brand : c.muted,
          fontWeight: current ? FontWeight.w600 : FontWeight.w500,
        ));
    final box = Container(
      height: 36,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: current ? c.brandTint : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: label,
    );
    if (crumb.onTap == null) return Semantics(selected: current, child: box);
    return Semantics(
      button: true,
      child: NdPressable(onTap: crumb.onTap, builder: (context, _) => box),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.row, required this.last, required this.onTap});
  final NdFileRow row;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final on = row.selected;
    return Semantics(
      button: true,
      selected: row.folder ? null : on,
      checked: row.folder ? null : on,
      label: row.folder
          ? NdStrings.fill(mo.filesOpenFolder, {'name': row.name})
          : NdStrings.fill(mo.filesSelectFile, {'name': row.name}),
      excludeSemantics: true,
      child: NdPressable(
        onTap: onTap,
        scale: false,
        builder: (context, states) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          decoration: BoxDecoration(
            color: on ? c.select : Colors.transparent,
            border: last ? null : Border(bottom: BorderSide(color: c.lineSoft)),
          ),
          child: Row(children: [
            if (row.folder)
              Icon(Icons.folder_outlined, size: 22, color: c.brand)
            else
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: on ? c.brand : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: on ? null : Border.all(color: c.line, width: 2),
                ),
                child: on ? Icon(Icons.check_rounded, size: 16, color: c.onBrand) : null,
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(row.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
                if (row.meta.isNotEmpty)
                  Text(row.meta, style: NdText.caption.copyWith(color: c.muted)),
              ]),
            ),
            if (row.folder) ...[
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
            ],
          ]),
        ),
      ),
    );
  }
}

class _TransferTile extends StatelessWidget {
  const _TransferTile({required this.row, required this.last, required this.onCancel});
  final NdTransferRow row;
  final bool last;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final failed = row.state == NdTransferState.failed;
    final running = row.state == NdTransferState.running;
    final canCancel = running || row.state == NdTransferState.queued;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: c.lineSoft))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: failed ? c.danger.withAlpha(0x1F) : c.brandTint, shape: BoxShape.circle),
            child: Icon(
              row.toPhone ? Icons.south_rounded : Icons.north_rounded,
              size: 18,
              color: failed ? c.danger : c.brand,
              semanticLabel: row.toPhone ? mo.filesFromPc : mo.filesFromPhone,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(row.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
              Text(row.meta, style: NdText.caption.copyWith(color: failed ? c.danger : c.muted)),
            ]),
          ),
          if (canCancel) ...[
            const SizedBox(width: 4),
            Semantics(
              button: true,
              label: NdStrings.fill(mo.filesCancelLabel, {'name': row.name}),
              excludeSemantics: true,
              child: NdPressable(
                onTap: onCancel,
                builder: (context, _) => Container(
                  height: 40,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(mo.filesCancel,
                      style: NdText.body.copyWith(fontSize: 14, color: c.danger, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ],
        ]),
        if (running) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: row.progress.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 250),
                curve: NdMotion.enter,
                builder: (context, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  backgroundColor: c.lineSoft,
                  valueColor: AlwaysStoppedAnimation(c.brand),
                  semanticsLabel: row.name,
                ),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text, this.spinner = false});
  final String text;
  final bool spinner;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (spinner) ...[
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: c.brand),
          ),
          const SizedBox(height: 12),
        ],
        Text(text, textAlign: TextAlign.center, style: NdText.body.copyWith(color: c.muted)),
      ]),
    );
  }
}

/// Asked once, before the first download: which phone folder gets the files.
class NdMobileFilesFolderSheet extends StatelessWidget {
  const NdMobileFilesFolderSheet({super.key, required this.onPick, required this.onLater});
  final VoidCallback onPick;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final mo = NdL.mo;
    return NdMobileChoiceSheet(
      icon: Icons.folder_open_rounded,
      title: mo.filesFolderTitle,
      text: mo.filesFolderText,
      okLabel: mo.filesFolderPick,
      okIcon: Icons.folder_outlined,
      cancelLabel: mo.filesNotNow,
      onOk: onPick,
      onCancel: onLater,
    );
  }
}

/// A short bottom sheet: what happens, do it, or not.
class NdMobileChoiceSheet extends StatelessWidget {
  const NdMobileChoiceSheet({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    required this.okLabel,
    required this.cancelLabel,
    required this.onOk,
    required this.onCancel,
    this.okIcon,
  });

  final IconData icon;
  final String title;
  final String text;
  final String okLabel;
  final IconData? okIcon;
  final String cancelLabel;
  final VoidCallback onOk;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Material(
      color: c.surfaceRaised,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Align(alignment: Alignment.centerLeft, child: Icon(icon, size: 32, color: c.brand)),
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text(title, style: NdText.heading.copyWith(color: c.ink)),
            ),
            const SizedBox(height: 8),
            Text(text, style: NdText.body.copyWith(color: c.muted)),
            const SizedBox(height: 20),
            NdButton(label: okLabel, icon: okIcon, size: NdButtonSize.large, expand: true, onPressed: onOk),
            const SizedBox(height: 8),
            NdButton(
              label: cancelLabel,
              variant: NdButtonVariant.ghost,
              size: NdButtonSize.large,
              expand: true,
              onPressed: onCancel,
            ),
          ]),
        ),
      ),
    );
  }
}
