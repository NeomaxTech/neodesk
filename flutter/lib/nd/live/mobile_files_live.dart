import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/dialog.dart' show clientClose;
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/file_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/utils/android_documents.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n.dart';
import '../pages/mobile_files_screen.dart';
import '../widgets/widgets.dart' show NdColors;
import 'live_common.dart';

const ndFilesDirKey = 'nd-files-download-dir';
const ndFilesDirNameKey = 'nd-files-download-dir-name';

String ndFileSize(num bytes) {
  final units = NdL.mo.filesUnits.split('|');
  var v = bytes.toDouble();
  var u = 0;
  while (v >= 1024 && u < units.length - 1) {
    v /= 1024;
    u++;
  }
  var text = u == 0 || v >= 10 ? v.round().toString() : v.toStringAsFixed(1);
  if (NdL.s.code != 'en') text = text.replaceAll('.', ',');
  return '$text ${units[u]}';
}

String _when(DateTime t) {
  final now = DateTime.now();
  final day = DateTime(t.year, t.month, t.day);
  final today = DateTime(now.year, now.month, now.day);
  if (day == today) return NdStrings.fill(NdL.mo.filesToday, {'time': ndClock(t)});
  if (today.difference(day).inDays == 1) return NdL.mo.filesYesterday;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.day)}.${two(t.month)}.${t.year}';
}

/// The technician's file transfer on the phone, on upstream's file model.
/// Upstream's page still starts and closes the connection.
class NdMobileFilesPage extends StatefulWidget {
  const NdMobileFilesPage({super.key, required this.id});
  final String id;

  @override
  State<NdMobileFilesPage> createState() => _NdMobileFilesPageState();
}

class _NdMobileFilesPageState extends State<NdMobileFilesPage> {
  NdFilesTab _tab = NdFilesTab.pc;
  bool _uploading = false;
  String? _dir;
  String? _dirName;

  FileModel get _model => gFFI.fileModel;
  FileController get _remote => _model.remoteController;

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    final dir = isIOS ? '' : bind.mainGetLocalOption(key: ndFilesDirKey);
    if (dir.isNotEmpty) {
      _dir = dir;
      final name = bind.mainGetLocalOption(key: ndFilesDirNameKey);
      _dirName = name.isNotEmpty ? name : dir.split('/').last;
    }
    gFFI.ffiModel.addListener(_changed);
    if (isAndroid) unawaited(_clearStaging());
  }

  /// On the iPhone downloads go to the app's Documents, which the Files app
  /// shows under On My iPhone.
  Future<bool> _iosFolder() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      _dir = docs.path;
      return true;
    } catch (e) {
      debugPrint('nd files: no documents folder: $e');
      showToast(NdL.mo.filesFailedToast);
      return false;
    }
  }

  @override
  void dispose() {
    gFFI.ffiModel.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  String _peer() {
    final alias = bind.mainGetPeerOptionSync(id: widget.id, key: 'alias');
    if (alias.isNotEmpty) return alias;
    final host = gFFI.ffiModel.pi.hostname;
    return host.isNotEmpty ? host : widget.id;
  }

  Future<String> _staging() async =>
      PathUtil.join(await AndroidDocuments.workspace(), 'nd-outgoing', false);

  Future<void> _clearStaging() async {
    try {
      final dir = Directory(await _staging());
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
  }

  // Crumbs -------------------------------------------------------------

  List<NdCrumb> _crumbs(String path, bool windows) {
    final mo = NdL.mo;
    void open(String p) {
      _remote.selectedItems.clear();
      _remote.openDirectory(p);
    }

    if (path.isEmpty) return [NdCrumb(mo.filesRoot)];
    final parts = windows && path == '/' ? <String>[] : PathUtil.split(path, windows);
    final crumbs = <NdCrumb>[];
    if (windows) crumbs.add(NdCrumb(mo.filesRoot, onTap: parts.isEmpty ? null : () => open('/')));
    var acc = '';
    for (var i = 0; i < parts.length; i++) {
      acc = i == 0 ? parts[0] : PathUtil.join(acc, parts[i], windows);
      final target = acc;
      final last = i == parts.length - 1;
      var label = parts[i];
      if (i == 0) label = windows ? label.replaceAll('\\', '') : mo.filesRoot;
      crumbs.add(NdCrumb(label, onTap: last ? null : () => open(target)));
    }
    return crumbs;
  }

  // Downloads ----------------------------------------------------------

  Future<bool> _chooseFolder({bool ask = true}) async {
    if (ask) {
      final go = await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) => ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: NdMobileFilesFolderSheet(
            onPick: () => Navigator.of(context).pop(true),
            onLater: () => Navigator.of(context).pop(false),
          ),
        ),
      );
      if (go != true) return false;
    }
    try {
      final picked = await AndroidDocuments.selectFolder();
      final path = picked?['path'] as String?;
      if (path == null || path.isEmpty) return false;
      final name = (picked?['name'] as String?) ?? path.split('/').last;
      await bind.mainSetLocalOption(key: ndFilesDirKey, value: path);
      await bind.mainSetLocalOption(key: ndFilesDirNameKey, value: name);
      if (mounted) {
        setState(() {
          _dir = path;
          _dirName = name;
        });
      }
      return true;
    } catch (e) {
      debugPrint('nd files: folder choice failed: $e');
      showToast(NdL.mo.filesFailedToast);
      return false;
    }
  }

  Future<void> _download() async {
    final items = _remote.selectedItems;
    if (items.items.isEmpty) return;
    if (_dir == null && !await (isIOS ? _iosFolder() : _chooseFolder())) return;
    final target = DirectoryData(
      FileDirectory()..path = _dir!,
      DirectoryOptions(home: _dir!, isWindows: false),
    );
    await _remote.sendFiles(items, target);
    items.clear();
    if (mounted) setState(() => _tab = NdFilesTab.queue);
  }

  // Uploads ------------------------------------------------------------

  Future<T> _picker<T>(Future<T> Function() action) async {
    gFFI.ffiModel.beginAndroidDocumentPicker();
    try {
      return await action();
    } finally {
      gFFI.ffiModel.endAndroidDocumentPicker();
    }
  }

  Future<void> _upload() async {
    final destination = _remote.directoryData();
    if (destination.directory.path.isEmpty) return;
    final remoteWindows = destination.options.isWindows;
    var failed = false;
    final entries = <Entry>[];
    setState(() => _uploading = true);
    if (isIOS) {
      try {
        final result = await FilePicker.platform.pickFiles(allowMultiple: true);
        for (final f in result?.files ?? const <PlatformFile>[]) {
          final path = f.path;
          if (path == null || !PathUtil.validName(f.name, remoteWindows)) {
            failed = true;
            continue;
          }
          final file = File(path);
          entries.add(Entry()
            ..entryType = 4
            ..name = f.name
            ..path = path
            ..size = f.size
            ..modifiedTime = (await file.lastModified()).millisecondsSinceEpoch ~/ 1000);
        }
        if (entries.isNotEmpty) {
          final items = SelectedItems(isLocal: true)..items.addAll(entries);
          await _model.localController.sendFiles(items, destination);
          if (mounted) setState(() => _tab = NdFilesTab.queue);
        }
      } catch (e) {
        debugPrint('nd files: upload failed: $e');
        failed = true;
      } finally {
        if (mounted) setState(() => _uploading = false);
      }
      if (failed) showToast(NdL.mo.filesFailedToast);
      return;
    }
    try {
      final picked = await _picker(
          () => gFFI.invokeMethodWithResult<List<dynamic>>(AndroidChannel.kPickImportFiles));
      if (picked == null || picked.isEmpty) return;
      final staging = await _staging();
      await Directory(staging).create(recursive: true);
      for (final one in picked) {
        final map = one as Map<dynamic, dynamic>;
        final uri = map['uri'] as String?;
        final name = (map['name'] as String?)?.replaceAll('\\', '/').split('/').last;
        if (uri == null ||
            name == null ||
            !PathUtil.validName(name, false) ||
            !PathUtil.validName(name, remoteWindows)) {
          failed = true;
          continue;
        }
        final path = PathUtil.join(staging, name, false);
        try {
          final ok = await gFFI.invokeMethod(AndroidChannel.kImportFile, {'uri': uri, 'path': path, 'overwrite': true});
          if (ok != true) {
            failed = true;
            continue;
          }
          final file = File(path);
          entries.add(Entry()
            ..entryType = 4
            ..name = name
            ..path = path
            ..size = await file.length()
            ..modifiedTime = (await file.lastModified()).millisecondsSinceEpoch ~/ 1000);
        } catch (e) {
          debugPrint('nd files: import failed: $e');
          failed = true;
        }
      }
      if (entries.isNotEmpty) {
        final items = SelectedItems(isLocal: true)..items.addAll(entries);
        await _model.localController.sendFiles(items, destination);
        if (mounted) setState(() => _tab = NdFilesTab.queue);
      }
    } catch (e) {
      debugPrint('nd files: upload failed: $e');
      failed = true;
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
    if (failed) showToast(NdL.mo.filesFailedToast);
  }

  // Queue --------------------------------------------------------------

  List<(JobProgress, NdTransferRow)> _queue() {
    final mo = NdL.mo;
    final jobs = _model.jobController.jobTable.where((j) => j.type == JobType.transfer).toList();
    final firstRunning = jobs.firstWhereOrNull((j) => j.state == JobState.inProgress);
    final out = <(JobProgress, NdTransferRow)>[];
    for (final j in jobs.reversed) {
      final from = j.isRemoteToLocal ? mo.filesFromPc : mo.filesFromPhone;
      final size = j.totalSize > 0 ? ndFileSize(j.totalSize) : '';
      final running = j == firstRunning;
      NdTransferState state;
      String meta;
      switch (j.state) {
        case JobState.inProgress:
        case JobState.paused:
        case JobState.none:
          state = running ? NdTransferState.running : NdTransferState.queued;
          if (running && j.totalSize > 0) {
            meta = [
              from,
              NdStrings.fill(mo.filesOf, {'done': ndFileSize(j.finishedSize), 'total': size}),
              if (j.speed > 0) NdStrings.fill(mo.filesSpeed, {'size': ndFileSize(j.speed)}),
            ].join(' · ');
          } else {
            meta = [from, if (size.isNotEmpty) size, if (!running) mo.filesQueued].join(' · ');
          }
          break;
        case JobState.done:
          if (j.err == 'cancel') {
            state = NdTransferState.canceled;
            meta = '$from · ${mo.filesCanceled}';
          } else {
            state = NdTransferState.done;
            meta = [from, if (size.isNotEmpty) size, j.err == 'skipped' ? mo.filesSkipped : mo.filesDone].join(' · ');
          }
          break;
        case JobState.error:
          state = NdTransferState.failed;
          meta = j.err.isEmpty ? '$from · ${mo.filesFailed}' : '$from · ${mo.filesFailed}: ${translate(j.err)}';
          break;
      }
      out.add((
        j,
        NdTransferRow(
          name: j.fileName.isNotEmpty ? j.fileName : j.jobName,
          toPhone: j.isRemoteToLocal,
          meta: meta,
          state: state,
          progress: j.percent,
        )
      ));
    }
    return out;
  }

  // Leaving ------------------------------------------------------------

  /// Upstream closes the file session as this page goes; the remote screen
  /// is a new connection, opened once that close is through.
  Future<void> _toScreen() async {
    final id = widget.id;
    Navigator.of(context).pop();
    for (var i = 0; i < 50 && gFFI.id.isNotEmpty; i++) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    await Future.delayed(const Duration(milliseconds: 200));
    final ctx = globalKey.currentContext;
    if (ctx != null && ctx.mounted) connect(ctx, id);
  }

  void _back() {
    if (_remote.selectedItems.items.isNotEmpty) {
      _remote.selectedItems.clear();
    } else if (_tab == NdFilesTab.queue) {
      setState(() => _tab = NdFilesTab.pc);
    } else if (_remote.history.isNotEmpty) {
      _remote.goBack();
    } else {
      clientClose(gFFI.sessionId, gFFI);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Scaffold(
        backgroundColor: c.surface,
        resizeToAvoidBottomInset: false,
        body: Obx(() {
          final dir = _remote.directory.value;
          final options = _remote.options.value;
          final selected = _remote.selectedItems.items;
          final queue = _queue();
          final rows = [
            for (final e in dir.entries)
              NdFileRow(
                name: e.name,
                folder: !e.isFile,
                selected: e.isFile && selected.contains(e),
                meta: e.isDrive
                    ? ''
                    : e.isFile
                        ? '${ndFileSize(e.size)} · ${_when(e.lastModified())}'
                        : (e.modifiedTime > 0 ? _when(e.lastModified()) : ''),
              ),
          ];
          final connected = gFFI.ffiModel.pi.isSet.value;
          // The iPhone's back swipe leaves when there is nothing to step back
          // from; Android's back button walks back first.
          final atRest = selected.isEmpty && _tab == NdFilesTab.pc && _remote.history.isEmpty;
          return PopScope(
            canPop: isIOS && atRest,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _back();
            },
            child: NdMobileFilesView(
            peer: connected ? _peer() : widget.id,
            tab: _tab,
            onTab: (t) => setState(() => _tab = t),
            crumbs: _crumbs(dir.path, options.isWindows),
            entries: rows,
            loading: dir.path.isEmpty,
            onEntry: (i) {
              final e = dir.entries[i];
              if (e.isFile) {
                if (selected.contains(e)) {
                  _remote.selectedItems.remove(e);
                } else {
                  _remote.selectedItems.add(e);
                }
              } else {
                _remote.selectedItems.clear();
                _remote.openDirectory(e.path);
              }
            },
            onRefresh: dir.path.isEmpty ? null : () => _remote.refresh(),
            selected: selected.length,
            onDownload: _download,
            onClearSelection: () => _remote.selectedItems.clear(),
            onUpload: dir.path.isEmpty || (options.isWindows && dir.path == '/') ? null : _upload,
            uploading: _uploading,
            queue: [for (final q in queue) q.$2],
            onCancel: (i) {
              final job = queue[i].$1;
              unawaited(_model.jobController.cancelJob(job.id));
            },
            onClearDone: () => _model.jobController.jobTable
                .removeWhere((j) => j.type == JobType.transfer && (j.state == JobState.done || j.state == JobState.error)),
            saveFolder: _dirName,
            saveNote: isIOS ? NdL.mo.filesSaveNoteIos : null,
            onChangeFolder: isIOS ? null : () => _chooseFolder(ask: false),
            onToScreen: connected ? _toScreen : null,
            onClose: () => clientClose(gFFI.sessionId, gFFI),
          ));
        }),
    );
  }
}
