import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'history_screen.dart';
import 'mobile_shell.dart';

/// Session history on the phone: grouped by day, a row opens to show the
/// note, the timeline and "Connect again". Notes are written on the
/// computer, so here they are read-only.
class NdMobileHistoryView extends StatelessWidget {
  const NdMobileHistoryView({
    super.key,
    required this.sessions,
    required this.dir,
    required this.onDir,
    required this.now,
    required this.onBack,
    this.expanded,
    this.onExpand,
    this.onReconnect,
    this.showIncoming = true,
    this.showOutgoing = true,
    this.loading = false,
    this.error,
  });

  final List<NdHistSession> sessions;
  final NdHistDir dir;
  final ValueChanged<NdHistDir> onDir;
  final DateTime now;
  final VoidCallback onBack;
  final String? expanded;
  final ValueChanged<String?>? onExpand;
  final ValueChanged<NdHistSession>? onReconnect;
  final bool showIncoming;
  final bool showOutgoing;
  final bool loading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final h = NdL.h;
    final rows = sessions.where((s) => s.dir == dir).toList()..sort((a, b) => b.start.compareTo(a.start));
    final days = <String, List<NdHistSession>>{};
    for (final s in rows) {
      days.putIfAbsent(ndHistDay(s.start, now), () => []).add(s);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      NdMobileBackBar(label: mo.navConnect, onBack: onBack),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
        child: Semantics(
          header: true,
          child: Text(mo.histTitle, style: NdText.title.copyWith(fontSize: 24, height: 30 / 24, color: c.ink)),
        ),
      ),
      if (showIncoming && showOutgoing)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Semantics(
            label: h.histWhose,
            container: true,
            child: _Tabs(
              value: dir,
              onChanged: onDir,
              items: [(NdHistDir.outgoing, h.histMine), (NdHistDir.incoming, mo.histToPhone)],
            ),
          ),
        ),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 24), children: [
          if (loading && sessions.isEmpty)
            LinearProgressIndicator(minHeight: 2, color: c.brand, backgroundColor: c.lineSoft),
          if (error != null) NdErrorBanner(text: NdStrings.fill(h.histLoadFailed, {'error': error!})),
          for (final e in days.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
              child: Semantics(
                header: true,
                child: Text(e.key, style: NdText.label.copyWith(color: c.muted)),
              ),
            ),
            NdMobileCard(
              child: Column(children: [
                for (var i = 0; i < e.value.length; i++)
                  _HistRow(
                    session: e.value[i],
                    now: now,
                    last: i == e.value.length - 1,
                    expanded: expanded == e.value[i].key,
                    onToggle: onExpand == null
                        ? null
                        : () => onExpand!(expanded == e.value[i].key ? null : e.value[i].key),
                    onReconnect: onReconnect,
                  ),
              ]),
            ),
            const SizedBox(height: 4),
          ],
          if (rows.isEmpty && !loading)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.line),
              ),
              child: Text(
                dir == NdHistDir.outgoing ? mo.histEmptyMine : mo.histEmptyMe,
                textAlign: TextAlign.center,
                style: NdText.body.copyWith(fontSize: 14, height: 20 / 14, color: c.muted),
              ),
            ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(dir == NdHistDir.outgoing ? mo.histFooterMine : mo.histFooterMe,
                style: NdText.caption.copyWith(color: c.muted)),
          ),
        ]),
      ),
    ]);
  }
}

class _Tabs<T> extends StatelessWidget {
  const _Tabs({required this.value, required this.onChanged, required this.items});
  final T value;
  final ValueChanged<T> onChanged;
  final List<(T, String)> items;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: c.lineSoft, borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        for (final (v, label) in items)
          Expanded(
            child: Semantics(
              button: true,
              selected: v == value,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(v),
                child: AnimatedContainer(
                  duration: NdMotion.toggleDuration,
                  curve: NdMotion.enter,
                  height: 36,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: v == value ? c.surfaceRaised : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: v == value
                        ? [BoxShadow(color: Colors.black.withAlpha(0x1F), blurRadius: 2, offset: const Offset(0, 1))]
                        : null,
                  ),
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NdText.body.copyWith(
                        fontSize: 14,
                        color: v == value ? c.ink : c.muted,
                        fontWeight: v == value ? FontWeight.w600 : FontWeight.w500,
                      )),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

class _HistRow extends StatelessWidget {
  const _HistRow({
    required this.session,
    required this.now,
    required this.last,
    required this.expanded,
    this.onToggle,
    this.onReconnect,
  });

  final NdHistSession session;
  final DateTime now;
  final bool last;
  final bool expanded;
  final VoidCallback? onToggle;
  final ValueChanged<NdHistSession>? onReconnect;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final h = NdL.h;
    final s = session;
    final ok = !s.declined;
    final initial = s.device.trim().isEmpty ? '?' : s.device.trim().characters.first.toUpperCase();
    final sub = s.declined
        ? (s.dir == NdHistDir.outgoing ? h.histNotHappened : h.histEvYouDeclined)
        : [
            s.live ? h.histNow : ndHistDuration(s.duration(now)),
            ndHistKindLabel(s).toLowerCase(),
            if (s.direct != null) s.direct! ? h.histDirect : h.histViaServer,
          ].join(' · ');
    final title = s.who != null && s.who!.isNotEmpty ? '${s.device} · ${s.who}' : s.device;
    return Container(
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.lineSoft)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
          button: true,
          expanded: expanded,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onToggle,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ok ? c.brandTint : c.lineSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Text(ok ? initial : '!',
                          style: NdText.body.copyWith(
                            color: ok ? c.brand : c.muted,
                            fontWeight: FontWeight.w700,
                          )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Expanded(
                            child: Text(title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 8),
                          Text(ndHistClock(s.start), style: NdText.data.copyWith(color: c.muted)),
                        ]),
                        Text(sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NdText.caption.copyWith(color: s.declined ? c.danger : c.muted)),
                      ]),
                    ),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: NdMotion.enterDuration,
                      curve: NdMotion.enter,
                      child: Icon(Icons.keyboard_arrow_down, color: c.muted),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: NdMotion.enterDuration,
          curve: NdMotion.enter,
          alignment: Alignment.topCenter,
          child: !expanded
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.fromLTRB(62, 0, 14, 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (s.note.trim().isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(8)),
                        child: Text(s.note,
                            style: NdText.body.copyWith(fontSize: 14, height: 20 / 14, color: c.ink)),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Text(ndFormatId(s.peerId), style: NdText.data.copyWith(color: c.muted)),
                    const SizedBox(height: 6),
                    for (final e in s.events)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(ndHistClock(e.time), style: NdText.data.copyWith(color: c.muted)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(e.text, style: NdText.caption.copyWith(color: c.ink))),
                        ]),
                      ),
                    if (s.dir == NdHistDir.outgoing && !s.live && onReconnect != null) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: NdButton(label: h.histReconnect, onPressed: () => onReconnect!(s)),
                      ),
                    ],
                  ]),
                ),
        ),
      ]),
    );
  }
}
