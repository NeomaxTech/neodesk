import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path_provider/path_provider.dart';

import '../pages/history_screen.dart';

/// Session history kept on this computer: one small JSON file per session,
/// so the technician's session windows and the connection-manager process
/// never write the same file. Kept for [retention]; the company-wide log
/// comes with the API (PUT /api/audit).
class NdHistoryStore {
  NdHistoryStore._();

  static const retention = Duration(days: 90);

  /// An open record not touched for this long lost its window (crash, power
  /// off); it is shown as ended at its last heartbeat.
  static const staleAfter = Duration(minutes: 3);
  static const heartbeat = Duration(minutes: 1);

  static Future<Directory>? _dir;

  static Future<Directory> dir() => _dir ??= () async {
        final base = await getApplicationSupportDirectory();
        final d = Directory('${base.path}${Platform.pathSeparator}nd-history');
        await d.create(recursive: true);
        return d;
      }();

  static Future<List<NdHistRecord>> loadRecords() async {
    final d = await dir();
    final now = DateTime.now();
    final out = <NdHistRecord>[];
    await for (final f in d.list(followLinks: false)) {
      if (f is! File || !f.path.endsWith('.json')) continue;
      try {
        final r = NdHistRecord.fromJson(jsonDecode(await f.readAsString()) as Map<String, dynamic>);
        if (now.difference(r.start) > retention) {
          await f.delete();
          continue;
        }
        out.add(r);
      } catch (_) {
        // Half-written or foreign file: skip it, a later write fixes it.
      }
    }
    out.sort((a, b) => b.start.compareTo(a.start));
    return out;
  }

  static Future<List<NdHistSession>> load() async {
    final now = DateTime.now();
    return [for (final r in await loadRecords()) r.toSession(now)];
  }

  static Future<File> _file(String key) async =>
      File('${(await dir()).path}${Platform.pathSeparator}$key.json');

  /// [touch] marks the session as still running (heartbeat). The note is
  /// only written by the history screen; a session's own writer keeps the
  /// note already on disk ([keepNote]).
  static Future<void> write(NdHistRecord r, {bool touch = true, bool keepNote = false}) async {
    if (touch) r.updated = DateTime.now();
    final f = await _file(r.key);
    if (keepNote && await f.exists()) {
      try {
        final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        r.note = (j['note'] ?? '') as String;
      } catch (_) {}
    }
    final tmp = File('${f.path}.${Random().nextInt(1 << 32)}.tmp');
    await tmp.writeAsString(jsonEncode(r.toJson()), flush: true);
    try {
      await tmp.rename(f.path);
    } catch (_) {
      // Windows refuses to replace a file another process has open.
      await f.writeAsString(jsonEncode(r.toJson()), flush: true);
      if (await tmp.exists()) await tmp.delete();
    }
  }

  static Future<NdHistRecord?> read(String key) async {
    final f = await _file(key);
    if (!await f.exists()) return null;
    return NdHistRecord.fromJson(jsonDecode(await f.readAsString()) as Map<String, dynamic>);
  }

  static Future<void> saveNote(String key, String note) async {
    final r = await read(key);
    if (r == null) throw StateError('no session $key');
    r.note = note;
    // A note doesn't make an abandoned session look alive.
    await write(r, touch: false);
  }

  /// An open outgoing record of [peerId] still being written (a tab moved to
  /// another window): the new window continues it.
  static Future<NdHistRecord?> findOpen(String peerId, NdHistDir dir) async {
    final now = DateTime.now();
    for (final r in await loadRecords()) {
      if (r.peerId == peerId && r.dir == dir && r.end == null && !r.declined &&
          now.difference(r.updated) < const Duration(minutes: 2)) {
        return r;
      }
    }
    return null;
  }

  /// Fires (debounced) when any session file changes.
  static Stream<void> changes() async* {
    final d = await dir();
    final ctrl = StreamController<void>();
    Timer? t;
    final sub = d.watch().listen((_) {
      t?.cancel();
      t = Timer(const Duration(milliseconds: 400), () => ctrl.add(null));
    }, onError: (_) {});
    ctrl.onCancel = () {
      t?.cancel();
      sub.cancel();
    };
    yield* ctrl.stream;
  }

  static String newKey(NdHistDir dir, String peerId) {
    final ms = DateTime.now().millisecondsSinceEpoch;
    final safe = peerId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
    return '$ms-${dir == NdHistDir.outgoing ? 'out' : 'in'}-$safe-${Random().nextInt(1 << 20)}';
  }
}

class NdHistRecord {
  NdHistRecord({
    required this.key,
    required this.dir,
    required this.start,
    required this.peerId,
    required this.device,
    DateTime? updated,
    this.end,
    this.who,
    this.kind = NdHistKind.control,
    this.kindLabel,
    this.direct,
    this.declined = false,
    this.note = '',
    List<NdHistEvent>? events,
  })  : updated = updated ?? start,
        events = events ?? [];

  final String key;
  final NdHistDir dir;
  final DateTime start;
  DateTime updated;
  DateTime? end;
  final String peerId;
  String device;
  String? who;
  NdHistKind kind;
  String? kindLabel;
  bool? direct;
  bool declined;
  String note;
  final List<NdHistEvent> events;

  void log(String text, [DateTime? at]) => events.add(NdHistEvent(at ?? DateTime.now(), text));

  NdHistSession toSession(DateTime now, {String? lostText}) {
    var end = this.end;
    var events = this.events;
    final live = end == null && !declined && now.difference(updated) < NdHistoryStore.staleAfter;
    if (end == null && !live && !declined) {
      end = updated;
      if (lostText != null) events = [...events, NdHistEvent(updated, lostText)];
    }
    return NdHistSession(
      key: key,
      dir: dir,
      start: start,
      end: end,
      live: live,
      peerId: peerId,
      device: device,
      who: who,
      kind: kind,
      kindLabel: kindLabel,
      direct: direct,
      declined: declined,
      note: note,
      events: events,
    );
  }

  Map<String, dynamic> toJson() => {
        'v': 1,
        'key': key,
        'dir': dir == NdHistDir.outgoing ? 'out' : 'in',
        'start': start.millisecondsSinceEpoch,
        'updated': updated.millisecondsSinceEpoch,
        if (end != null) 'end': end!.millisecondsSinceEpoch,
        'peer': peerId,
        'device': device,
        if (who != null) 'who': who,
        'kind': kind.name,
        if (kindLabel != null) 'kindLabel': kindLabel,
        if (direct != null) 'direct': direct,
        if (declined) 'declined': true,
        if (note.isNotEmpty) 'note': note,
        'events': [
          for (final e in events) {'t': e.time.millisecondsSinceEpoch, 'x': e.text},
        ],
      };

  static DateTime _t(Object? v) => DateTime.fromMillisecondsSinceEpoch((v as num).toInt());

  factory NdHistRecord.fromJson(Map<String, dynamic> j) => NdHistRecord(
        key: j['key'] as String,
        dir: j['dir'] == 'in' ? NdHistDir.incoming : NdHistDir.outgoing,
        start: _t(j['start']),
        updated: _t(j['updated'] ?? j['start']),
        end: j['end'] == null ? null : _t(j['end']),
        peerId: (j['peer'] ?? '') as String,
        device: (j['device'] ?? '') as String,
        who: j['who'] as String?,
        kind: NdHistKind.values.firstWhere((k) => k.name == j['kind'], orElse: () => NdHistKind.control),
        kindLabel: j['kindLabel'] as String?,
        direct: j['direct'] as bool?,
        declined: j['declined'] == true,
        note: (j['note'] ?? '') as String,
        events: [
          for (final e in (j['events'] as List? ?? const []))
            NdHistEvent(_t((e as Map)['t']), (e['x'] ?? '') as String),
        ],
      );
}

/// Writes one session as it goes: [save] after each change, a heartbeat
/// while it is open, [finish] at the end.
class NdHistWriter {
  NdHistWriter(this.record) {
    _beat = Timer.periodic(NdHistoryStore.heartbeat, (_) => save());
  }

  final NdHistRecord record;
  Timer? _beat;
  Future<void> _last = Future.value();

  /// Writes are queued so an early one never lands after a later one.
  Future<void> save() {
    _last = _last.then((_) => NdHistoryStore.write(record, keepNote: true)).catchError((_) {});
    return _last;
  }

  Future<void> finish({String? text, bool declined = false}) {
    _beat?.cancel();
    _beat = null;
    if (declined) {
      record.declined = true;
    } else {
      record.end ??= DateTime.now();
    }
    if (text != null) record.log(text);
    return save();
  }

  /// Stops the heartbeat without ending the session (its tab moved to
  /// another window, which continues the record).
  Future<void> detach() {
    _beat?.cancel();
    _beat = null;
    return save();
  }

  bool get open => _beat != null;
}
