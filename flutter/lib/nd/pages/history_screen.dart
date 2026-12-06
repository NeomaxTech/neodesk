import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';

/// Whose sessions: the technician's own connections out, or connections to
/// this computer.
enum NdHistDir { outgoing, incoming }

enum NdHistPeriod { last7, last30, thisMonth }

/// What happened in the session, shown as chips.
enum NdHistKind { control, viewOnly, files, other }

class NdHistEvent {
  const NdHistEvent(this.time, this.text);
  final DateTime time;
  final String text;
}

class NdHistSession {
  const NdHistSession({
    required this.key,
    required this.dir,
    required this.start,
    required this.peerId,
    required this.device,
    this.end,
    this.live = false,
    this.who,
    this.kind = NdHistKind.control,
    this.kindLabel,
    this.direct,
    this.declined = false,
    this.note = '',
    this.events = const [],
  });

  final String key;
  final NdHistDir dir;
  final DateTime start;

  /// Null while [live], or when the session never got going.
  final DateTime? end;
  final bool live;
  final String peerId;

  /// The other computer (outgoing) or the person who connected (incoming).
  final String device;
  final String? who;
  final NdHistKind kind;

  /// Shown instead of the kind's own label, e.g. "TCP tunneling".
  final String? kindLabel;
  final bool? direct;
  final bool declined;
  final String note;
  final List<NdHistEvent> events;

  Duration duration(DateTime now) {
    if (declined) return Duration.zero;
    final d = (end ?? now).difference(start);
    return d.isNegative ? Duration.zero : d;
  }
}

enum NdNoteState { idle, saving, saved, failed }

DateTime ndHistPeriodStart(NdHistPeriod p, DateTime now) => switch (p) {
      NdHistPeriod.last7 => DateTime(now.year, now.month, now.day - 6),
      NdHistPeriod.last30 => DateTime(now.year, now.month, now.day - 29),
      NdHistPeriod.thisMonth => DateTime(now.year, now.month, 1),
    };

/// Sessions of one direction and period that match [query] (device, who or
/// ID; spaces in the ID are ignored), newest first.
List<NdHistSession> ndFilterHistory(
  List<NdHistSession> all, {
  required NdHistDir dir,
  required NdHistPeriod period,
  required DateTime now,
  String query = '',
}) {
  final from = ndHistPeriodStart(period, now);
  final q = query.trim().toLowerCase();
  final digits = q.replaceAll(' ', '');
  final out = all.where((s) {
    if (s.dir != dir || s.start.isBefore(from)) return false;
    if (q.isEmpty) return true;
    if (s.device.toLowerCase().contains(q)) return true;
    if ((s.who ?? '').toLowerCase().contains(q)) return true;
    return digits.isNotEmpty && s.peerId.replaceAll(' ', '').toLowerCase().contains(digits);
  }).toList()
    ..sort((a, b) => b.start.compareTo(a.start));
  return out;
}

/// The plural form for [n] from "one|few|many" forms.
String ndHistPlural(int n, String forms, String code) {
  final f = forms.split('|');
  String pick(int i) => f[i.clamp(0, f.length - 1)];
  if (code == 'ru') {
    final m10 = n % 10, m100 = n % 100;
    if (m10 == 1 && m100 != 11) return pick(0);
    if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return pick(1);
    return pick(2);
  }
  if (code == 'az') return pick(0);
  return n == 1 ? pick(0) : pick(1);
}

String ndHistDuration(Duration d) {
  final h = NdL.h;
  final mins = d.inMinutes;
  if (mins < 1) return h.histUnderMinute;
  if (mins < 60) return NdStrings.fill(h.histMinutes, {'m': '$mins'});
  return NdStrings.fill(h.histHoursMinutes, {'h': '${mins ~/ 60}', 'm': '${mins % 60}'});
}

String ndHistClock(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String ndHistDay(DateTime t, DateTime now) {
  final h = NdL.h;
  final day = DateTime(t.year, t.month, t.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return h.histToday;
  if (diff == 1) return h.histYesterday;
  final months = h.histMonths.split('|');
  final m = months[(t.month - 1).clamp(0, months.length - 1)];
  final base = NdL.s.code == 'en' ? '$m ${t.day}' : '${t.day} $m';
  return t.year == now.year ? base : '$base ${t.year}';
}

String ndHistKindLabel(NdHistSession s) {
  if (s.kindLabel != null) return s.kindLabel!;
  final h = NdL.h;
  return switch (s.kind) {
    NdHistKind.control => h.histControl,
    NdHistKind.viewOnly => h.histViewOnly,
    NdHistKind.files => h.histFileTransfer,
    NdHistKind.other => h.histControl,
  };
}

/// Session history: the technician's connections and connections to this
/// computer, with a timeline and a note for the client report.
class NdHistoryView extends StatelessWidget {
  const NdHistoryView({
    super.key,
    required this.sessions,
    required this.dir,
    required this.onDir,
    required this.period,
    required this.onPeriod,
    required this.query,
    required this.now,
    this.selected,
    this.onSelect,
    this.note,
    this.noteState = NdNoteState.idle,
    this.onSaveNote,
    this.onReconnect,
    this.orgName,
    this.showIncoming = true,
    this.showOutgoing = true,
    this.loading = false,
    this.error,
    this.showTitle = true,
  });

  final List<NdHistSession> sessions;
  final NdHistDir dir;
  final ValueChanged<NdHistDir> onDir;
  final NdHistPeriod period;
  final ValueChanged<NdHistPeriod> onPeriod;
  final TextEditingController query;
  final DateTime now;

  /// Key of the session in the details panel; the first row when null.
  final String? selected;
  final ValueChanged<String>? onSelect;

  /// The note of the selected outgoing session.
  final TextEditingController? note;
  final NdNoteState noteState;
  final VoidCallback? onSaveNote;
  final ValueChanged<NdHistSession>? onReconnect;
  final String? orgName;
  final bool showIncoming;
  final bool showOutgoing;
  final bool loading;
  final String? error;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final h = NdL.h;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: query,
        builder: (context, q, _) {
          final rows = ndFilterHistory(sessions, dir: dir, period: period, now: now, query: q.text);
          final inPeriod = q.text.trim().isEmpty
              ? rows
              : ndFilterHistory(sessions, dir: dir, period: period, now: now);
          NdHistSession? pick;
          for (final r in rows) {
            if (r.key == selected) pick = r;
          }
          pick ??= rows.isEmpty ? null : rows.first;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                if (showTitle)
                  Semantics(
                    header: true,
                    child: Text(NdL.s.navHistory, style: NdText.title.copyWith(color: c.ink)),
                  ),
                if (showIncoming && showOutgoing)
                  Semantics(
                    label: h.histWhose,
                    container: true,
                    child: NdSegmented<NdHistDir>(
                      segments: [
                        NdSegment(NdHistDir.outgoing, h.histMine),
                        NdSegment(NdHistDir.incoming, h.histToThisComputer),
                      ],
                      value: dir,
                      onChanged: onDir,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
              SizedBox(width: 280, child: _HistSearch(controller: query)),
              Semantics(
                label: h.histPeriod,
                container: true,
                child: NdSegmented<NdHistPeriod>(
                  segments: [
                    NdSegment(NdHistPeriod.last7, h.histLast7),
                    NdSegment(NdHistPeriod.last30, h.histLast30),
                    NdSegment(NdHistPeriod.thisMonth, h.histThisMonth),
                  ],
                  value: period,
                  onChanged: onPeriod,
                ),
              ),
              if (inPeriod.isNotEmpty)
                Text(_summary(inPeriod), style: NdText.caption.copyWith(color: c.muted)),
            ]),
            if (error != null) ...[
              const SizedBox(height: 16),
              NdErrorBanner(text: NdStrings.fill(h.histLoadFailed, {'error': error!})),
            ],
            const SizedBox(height: 20),
            Expanded(
              child: LayoutBuilder(builder: (context, box) {
                final list = _list(context, rows, inPeriod.isEmpty, pick);
                if (pick == null) return Align(alignment: Alignment.topCenter, child: list);
                final details = _HistDetails(
                  key: ValueKey(pick.key),
                  session: pick,
                  now: now,
                  note: note,
                  noteState: noteState,
                  onSaveNote: onSaveNote,
                  onReconnect: onReconnect,
                  orgName: orgName,
                );
                if (box.maxWidth >= 880) {
                  return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: Align(alignment: Alignment.topCenter, child: list)),
                    const SizedBox(width: 16),
                    SizedBox(width: 360, child: details),
                  ]);
                }
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Flexible(flex: 3, child: Align(alignment: Alignment.topCenter, child: list)),
                  const SizedBox(height: 16),
                  Flexible(flex: 2, child: details),
                ]);
              }),
            ),
            const SizedBox(height: 12),
            Text(h.histLocalOnly, style: NdText.caption.copyWith(color: c.muted)),
          ]);
        },
      ),
    );
  }

  String _summary(List<NdHistSession> rows) {
    final h = NdL.h;
    final code = NdL.s.code;
    final n = rows.length;
    if (dir == NdHistDir.incoming) {
      return '$n ${ndHistPlural(n, h.histConnectionForms, code)}';
    }
    var total = Duration.zero;
    for (final r in rows) {
      total += r.duration(now);
    }
    return '$n ${ndHistPlural(n, h.histSessionForms, code)} · ${ndHistDuration(total)}';
  }

  Widget _list(BuildContext context, List<NdHistSession> rows, bool periodEmpty, NdHistSession? pick) {
    final c = NdColors.of(context);
    final h = NdL.h;
    Widget body;
    if (loading && sessions.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.all(24),
        child: LinearProgressIndicator(minHeight: 2, color: c.brand, backgroundColor: c.lineSoft),
      );
    } else if (rows.isEmpty) {
      final text = sessions.isEmpty
          ? h.histEmptyAll
          : !periodEmpty
              ? h.histNothingFound
              : dir == NdHistDir.incoming
                  ? h.histEmptyIn
                  : h.histEmptyPeriod;
      body = SizedBox(
        width: double.infinity,
        child: NdEmptyState(
          icon: periodEmpty ? Icons.history : Icons.search_off,
          text: text,
        ),
      );
    } else {
      body = Semantics(
        label: h.histSessions,
        container: true,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: rows.length,
          itemBuilder: (context, i) => _HistRow(
            session: rows[i],
            now: now,
            selected: rows[i].key == pick?.key,
            last: i == rows.length - 1,
            onTap: onSelect == null ? null : () => onSelect!(rows[i].key),
          ),
        ),
      );
    }
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.line),
      ),
      child: body,
    );
  }
}

class _HistRow extends StatelessWidget {
  const _HistRow({
    required this.session,
    required this.now,
    required this.selected,
    required this.last,
    this.onTap,
  });

  final NdHistSession session;
  final DateTime now;
  final bool selected;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final h = NdL.h;
    final s = session;
    final String? mark;
    final Color markColor;
    if (s.declined) {
      mark = h.histDeclinedShort;
      markColor = c.danger;
    } else if (s.live) {
      mark = h.histNow;
      markColor = c.brand;
    } else if (s.dir == NdHistDir.outgoing) {
      mark = s.note.trim().isEmpty ? h.histNoNote : h.histHasNote;
      markColor = c.muted;
    } else {
      mark = null;
      markColor = c.muted;
    }
    final who = [
      if (s.who != null && s.who!.isNotEmpty) s.who!,
      if (s.who == null || s.who!.isEmpty) ndFormatId(s.peerId),
    ].join(' · ');
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: NdMotion.toggleDuration,
            curve: NdMotion.enter,
            decoration: BoxDecoration(
              color: selected ? c.select : Colors.transparent,
              border: Border(
                left: BorderSide(color: selected ? c.brand : Colors.transparent, width: 3),
                bottom: last ? BorderSide.none : BorderSide(color: c.lineSoft),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(13, 12, 16, 12),
            child: Row(children: [
              SizedBox(
                width: 84,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(ndHistDay(s.start, now),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NdText.caption.copyWith(color: c.muted)),
                  Text(ndHistClock(s.start), style: NdText.data.copyWith(color: c.ink)),
                ]),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.device,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                  Text(who,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NdText.caption.copyWith(color: c.muted)),
                ]),
              ),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(s.declined ? '—' : ndHistDuration(s.duration(now)),
                    style: NdText.data.copyWith(color: c.ink)),
                if (mark != null)
                  Text(mark, style: NdText.label.copyWith(color: markColor, fontWeight: FontWeight.w400)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

class _HistDetails extends StatelessWidget {
  const _HistDetails({
    super.key,
    required this.session,
    required this.now,
    this.note,
    this.noteState = NdNoteState.idle,
    this.onSaveNote,
    this.onReconnect,
    this.orgName,
  });

  final NdHistSession session;
  final DateTime now;
  final TextEditingController? note;
  final NdNoteState noteState;
  final VoidCallback? onSaveNote;
  final ValueChanged<NdHistSession>? onReconnect;
  final String? orgName;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final h = NdL.h;
    final s = session;
    final chips = <(String, bool)>[
      if (s.declined) (h.histDeclined, true) else (ndHistKindLabel(s), false),
      if (s.direct != null) (s.direct! ? h.histDirect : h.histViaServer, false),
    ];
    final String? state = s.declined
        ? (s.dir == NdHistDir.outgoing ? h.histNotHappened : null)
        : s.live
            ? h.histNow
            : ndHistDuration(s.duration(now));
    final when = [
      '${ndHistDay(s.start, now)}, ${ndHistClock(s.start)}',
      if (state != null) state,
    ].join(' · ');
    final outgoing = s.dir == NdHistDir.outgoing;
    return Semantics(
      label: h.histDetails,
      container: true,
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.line),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(s.device, style: NdText.heading.copyWith(color: c.ink)),
            const SizedBox(height: 2),
            Text.rich(
              TextSpan(children: [
                TextSpan(text: ndFormatId(s.peerId), style: NdText.data),
                if (s.who != null && s.who!.isNotEmpty) TextSpan(text: ' · ${s.who}'),
              ]),
              style: NdText.caption.copyWith(color: c.muted),
            ),
            Text(when, style: NdText.caption.copyWith(color: c.muted)),
            const SizedBox(height: 16),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final (label, danger) in chips) _Chip(label: label, danger: danger),
            ]),
            if (s.events.isNotEmpty) ...[
              const SizedBox(height: 12),
              NdEventLog(events: [
                for (final e in s.events) NdEvent(time: ndHistClock(e.time), text: e.text),
              ]),
            ],
            const SizedBox(height: 16),
            if (outgoing && !s.declined && note != null) ...[
              _NoteField(controller: note!, enabled: noteState != NdNoteState.saving),
              const SizedBox(height: 6),
              Text(h.histNoteLocal, style: NdText.caption.copyWith(color: c.muted)),
              const SizedBox(height: 16),
            ],
            if (outgoing)
              Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                if (onReconnect != null && !s.live)
                  NdButton(
                    label: h.histReconnect,
                    icon: Icons.desktop_windows_outlined,
                    onPressed: () => onReconnect!(s),
                  ),
                if (!s.declined && note != null && onSaveNote != null)
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: note!,
                    builder: (context, v, _) => NdButton(
                      label: h.histSaveNote,
                      variant: NdButtonVariant.secondary,
                      onPressed: noteState == NdNoteState.saving || v.text.trim() == s.note.trim()
                          ? null
                          : onSaveNote,
                    ),
                  ),
                AnimatedSwitcher(
                  duration: NdMotion.enterDuration,
                  switchInCurve: NdMotion.enter,
                  child: switch (noteState) {
                    NdNoteState.saved => Text(h.histNoteSaved,
                        key: const ValueKey('saved'), style: NdText.caption.copyWith(color: c.muted)),
                    NdNoteState.failed => Text(h.histNoteFailed,
                        key: const ValueKey('failed'), style: NdText.caption.copyWith(color: c.danger)),
                    _ => const SizedBox.shrink(key: ValueKey('idle')),
                  },
                ),
              ])
            else
              Text(
                orgName == null || orgName!.isEmpty
                    ? h.histInboundHintNoOrg
                    : NdStrings.fill(h.histInboundHint, {'org': orgName!}),
                style: NdText.caption.copyWith(color: c.muted),
              ),
          ]),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.danger = false});
  final String label;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final fg = danger ? c.danger : c.brand;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: danger ? c.danger.withOpacity(0.12) : c.brandTint,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: NdText.label.copyWith(color: fg, height: 18 / 12)),
    );
  }
}

class _NoteField extends StatelessWidget {
  const _NoteField({required this.controller, this.enabled = true});
  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final h = NdL.h;
    OutlineInputBorder border(Color color, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: color, width: w),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(h.histNoteLabel, style: NdText.caption.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        enabled: enabled,
        minLines: 3,
        maxLines: 6,
        maxLength: 2000,
        buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
        style: NdText.body.copyWith(color: c.ink, fontSize: 14, height: 20 / 14),
        cursorColor: c.brand,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: c.surfaceRaised,
          hintText: h.histNotePlaceholder,
          hintStyle: NdText.body.copyWith(color: c.muted, fontSize: 14, height: 20 / 14),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: border(c.line),
          enabledBorder: border(c.line),
          disabledBorder: border(c.lineSoft),
          focusedBorder: border(c.brand, 2),
        ),
      ),
    ]);
  }
}

class _HistSearch extends StatelessWidget {
  const _HistSearch({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final h = NdL.h;
    OutlineInputBorder border(Color color, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: color, width: w),
        );
    return Semantics(
      label: h.histSearchLabel,
      textField: true,
      child: SizedBox(
        height: 40,
        child: TextField(
          controller: controller,
          style: NdText.body.copyWith(color: c.ink),
          cursorColor: c.brand,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: c.surfaceRaised,
            hintText: h.histSearch,
            hintStyle: NdText.body.copyWith(color: c.muted),
            prefixIcon: Icon(Icons.search, size: 18, color: c.muted),
            prefixIconConstraints: const BoxConstraints(minWidth: 36),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, v, _) => v.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      icon: Icon(Icons.close, size: 16, color: c.muted),
                      tooltip: NdL.s.close,
                      splashRadius: 16,
                      onPressed: controller.clear,
                    ),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: border(c.line),
            enabledBorder: border(c.line),
            focusedBorder: border(c.brand, 2),
          ),
        ),
      ),
    );
  }
}
