import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart' hide Dialog;
import 'package:flutter_hbb/common/widgets/peer_card.dart' show connectInPeerTab;
import 'package:flutter_hbb/models/ab_model.dart' show ForcePullAb;
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/models/peer_tab_model.dart' show PeerTabIndex;
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';

import '../l10n.dart';
import '../pages/address_book_screen.dart';
import '../widgets/widgets.dart';
import 'live_common.dart';

const _kSourceOption = 'nd-ab-source';

/// The address book section of the main window, fed by upstream's peer
/// models: the company books (AbModel), recents, favourites, the local
/// network and the team's accessible devices.
class NdAddressBookLive extends StatefulWidget {
  const NdAddressBookLive({super.key, this.onSignIn});

  final VoidCallback? onSignIn;

  @override
  State<NdAddressBookLive> createState() => _NdAddressBookLiveState();
}

class _NdAddressBookLiveState extends State<NdAddressBookLive> {
  final _query = TextEditingController();
  NdAbSource? _source;
  String? _group;
  Set<String> _favs = {};
  Timer? _onlineTimer;
  Peers? _listening;
  Worker? _accountWorker;

  bool get _signedIn => gFFI.userModel.userName.value.isNotEmpty;

  bool get _bookEnabled => !(bind.isDisableAb() || bind.isDisableAccount());
  bool get _teamEnabled => !(bind.isDisableGroupPanel() || bind.isDisableAccount());
  bool get _lanEnabled =>
      bind.mainGetLocalOption(key: 'disable-discovery-panel') != 'Y';

  List<NdAbSource> _sources() => [
        if (_bookEnabled) NdAbSource.book,
        NdAbSource.recent,
        NdAbSource.favorites,
        if (_lanEnabled) NdAbSource.lan,
        if (_teamEnabled && _signedIn) NdAbSource.team,
      ];

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    final saved = bind.getLocalFlutterOption(k: _kSourceOption);
    _source = NdAbSource.values.where((s) => s.name == saved).firstOrNull;
    _loadFavs();
    _onlineTimer = Timer.periodic(const Duration(seconds: 30), (_) => _queryOnlines());
    WidgetsBinding.instance.addPostFrameCallback((_) => _load(_current()));
    // Signing in or out changes which sources exist and what the book holds.
    _accountWorker = ever<String>(gFFI.userModel.userName, (_) {
      if (mounted) _load(_current());
    });
  }

  @override
  void dispose() {
    _onlineTimer?.cancel();
    _accountWorker?.dispose();
    _listening?.removeListener(_peersChanged);
    _query.dispose();
    super.dispose();
  }

  NdAbSource _current() {
    final sources = _sources();
    final s = _source;
    if (s != null && sources.contains(s)) {
      // The company book without an account shows the sign-in prompt; once
      // signed in it is the natural place to land.
      return s;
    }
    return _signedIn && sources.contains(NdAbSource.book) ? NdAbSource.book : NdAbSource.recent;
  }

  Peers _peers(NdAbSource s) => switch (s) {
        NdAbSource.book => gFFI.abModel.peersModel,
        NdAbSource.recent => gFFI.recentPeersModel,
        NdAbSource.favorites => gFFI.favoritePeersModel,
        NdAbSource.lan => gFFI.lanPeersModel,
        NdAbSource.team => gFFI.groupModel.peersModel,
      };

  PeerTabIndex _tab(NdAbSource s) => switch (s) {
        NdAbSource.book => PeerTabIndex.ab,
        NdAbSource.recent => PeerTabIndex.recent,
        NdAbSource.favorites => PeerTabIndex.fav,
        NdAbSource.lan => PeerTabIndex.lan,
        NdAbSource.team => PeerTabIndex.group,
      };

  void _listen(Peers peers) {
    if (identical(_listening, peers)) return;
    _listening?.removeListener(_peersChanged);
    _listening = peers;
    peers.addListener(_peersChanged);
  }

  int _lastCount = -1;
  void _peersChanged() {
    final n = _listening?.peers.length ?? 0;
    if (n != _lastCount) {
      _lastCount = n;
      _queryOnlines();
    }
  }

  void _queryOnlines() {
    final peers = _listening?.peers ?? const <Peer>[];
    final ids = peers.take(100).map((p) => p.id).toList();
    if (ids.isNotEmpty) bind.queryOnlines(ids: ids);
  }

  Future<void> _loadFavs() async {
    final favs = await bind.mainGetFav();
    if (mounted) setState(() => _favs = favs.toSet());
  }

  void _load(NdAbSource s) {
    switch (s) {
      case NdAbSource.book:
        if (_signedIn) {
          gFFI.abModel.pullAb(force: ForcePullAb.listAndCurrent, quiet: false);
        }
      case NdAbSource.recent:
        bind.mainLoadRecentPeers();
      case NdAbSource.favorites:
        bind.mainLoadFavPeers();
      case NdAbSource.lan:
        bind.mainLoadLanPeers();
      case NdAbSource.team:
        if (_signedIn) gFFI.groupModel.pull(force: true, quiet: false);
    }
  }

  void _select(NdAbSource s) {
    setState(() {
      _source = s;
      _group = null;
    });
    bind.setLocalFlutterOption(k: _kSourceOption, v: s.name);
    _load(s);
  }

  NdAbDevice _device(Peer p, NdAbSource s) {
    final name = p.alias.isNotEmpty
        ? p.alias
        : (p.hostname.isNotEmpty ? p.hostname : ndFormatId(p.id));
    final String? client = switch (s) {
      NdAbSource.team => p.device_group_name.isNotEmpty ? p.device_group_name : null,
      _ => p.tags.isNotEmpty ? p.tags.map((t) => '$t').join(', ') : null,
    };
    return NdAbDevice(
      id: p.id,
      name: name,
      client: client,
      system: p.platform.isEmpty ? null : p.platform,
      status: p.online ? NdStatus.online : NdStatus.offline,
      favorite: _favs.contains(p.id),
    );
  }

  Peer? _peer(NdAbSource s, String id) =>
      _peers(s).peers.firstWhereOrNull((p) => p.id == id);

  void _connect(NdAbSource s, String id, {bool files = false}) {
    final peer = _peer(s, id);
    if (peer == null) {
      connect(context, id, isFileTransfer: files);
    } else {
      connectInPeerTab(context, peer, _tab(s), isFileTransfer: files);
    }
  }

  Future<void> _setFavorite(String id, bool on) async {
    final favs = (await bind.mainGetFav()).toList();
    var changed = false;
    if (on && !favs.contains(id)) {
      favs.add(id);
      changed = true;
    } else if (!on) {
      changed = favs.remove(id);
    }
    if (changed) {
      await bind.mainStoreFav(favs: favs);
      bind.mainLoadFavPeers();
    }
    await _loadFavs();
  }

  bool _canRemove(NdAbSource s) => switch (s) {
        NdAbSource.book => gFFI.abModel.current.canWrite(),
        NdAbSource.team => false,
        _ => true,
      };

  Future<void> _remove(NdAbSource s, String id) async {
    final m = NdL.m;
    final d = _peer(s, id);
    final name = d == null ? ndFormatId(id) : _device(d, s).name;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: NdConfirmView(
          title: NdStrings.fill(m.abRemoveConfirm, {'name': name}),
          text: s == NdAbSource.book ? m.abRemoveBookHint : null,
          action: m.abRemoveAction,
          danger: true,
          onConfirm: () => Navigator.of(context).pop(true),
          onCancel: () => Navigator.of(context).pop(false),
        ),
      ),
    );
    if (ok != true) return;
    switch (s) {
      case NdAbSource.recent:
        await bind.mainRemovePeer(id: id);
        bind.mainLoadRecentPeers();
      case NdAbSource.favorites:
        await _setFavorite(id, false);
      case NdAbSource.lan:
        await bind.mainRemoveDiscovered(id: id);
        bind.mainLoadLanPeers();
      case NdAbSource.book:
        await gFFI.abModel.deletePeers([id]);
      case NdAbSource.team:
        break;
    }
  }

  Future<void> _addDevice() async {
    final ab = gFFI.abModel;
    final books = ab.addressBookNames();
    await showDialog<void>(
      context: context,
      builder: (context) => _AddDeviceDialog(
        bookName: books.length > 1 ? ab.translatedName(ab.currentName.value) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Rx reads first: Obx must see them on every build.
      final signedIn = _signedIn;
      final ab = gFFI.abModel;
      final bookName = ab.currentName.value;
      final tags = ab.currentAbTags.toList();
      final abLoading = ab.currentAbLoading.value;
      final abError = ab.abPullError.value;
      final teamLoading = gFFI.groupModel.groupLoading.value;
      final teamError = gFFI.groupModel.groupLoadError.value;

      final source = _current();
      final peers = _peers(source);
      _listen(peers);
      return AnimatedBuilder(
        animation: peers,
        builder: (context, _) {
          final all = [for (final p in peers.peers) _device(p, source)];
          final isBook = source == NdAbSource.book;
          final groups = isBook
              ? [
                  for (final t in tags)
                    NdAbGroup(t, peers.peers.where((p) => p.tags.contains(t)).length),
                ]
              : const <NdAbGroup>[];
          final group = isBook && tags.contains(_group) ? _group : null;
          final shown = group == null
              ? all
              : [
                  for (final p in peers.peers)
                    if (p.tags.contains(group)) _device(p, source),
                ];
          final needsAccount = (isBook || source == NdAbSource.team) && !signedIn;
          final books = isBook ? ab.addressBookNames() : const <String>[];
          final canWrite = isBook && signedIn && ab.current.canWrite();
          final loading = switch (source) {
            NdAbSource.book => abLoading,
            NdAbSource.team => teamLoading,
            _ => false,
          };
          final error = switch (source) {
            NdAbSource.book => abError,
            NdAbSource.team => teamError,
            _ => '',
          };
          return NdAddressBookView(
            showTitle: true,
            sources: _sources(),
            source: source,
            onSource: _select,
            books: [for (final b in books) MapEntry(b, ab.translatedName(b))],
            book: bookName,
            onBook: (b) => ab.setCurrentName(b),
            groups: groups,
            allCount: isBook ? all.length : null,
            group: group,
            onGroup: (g) => setState(() => _group = g),
            query: _query,
            devices: shown,
            loading: loading,
            error: error.isEmpty ? null : error,
            onRetry: () => _load(source),
            signedOut: needsAccount,
            onSignIn: widget.onSignIn,
            readOnly: isBook && signedIn && !ab.current.canWrite() && ab.current.name().isNotEmpty,
            onAdd: canWrite ? _addDevice : null,
            onScan: source == NdAbSource.lan ? () => bind.mainDiscover() : null,
            onRefresh: needsAccount || source == NdAbSource.lan
                ? null
                : () => _load(source),
            onConnect: (id) => _connect(source, id),
            onFiles: (id) => _connect(source, id, files: true),
            onFavorite: source == NdAbSource.team ? null : _setFavorite,
            onRemove: _canRemove(source) ? (id) => _remove(source, id) : null,
          );
        },
      );
    });
  }
}

class _AddDeviceDialog extends StatefulWidget {
  const _AddDeviceDialog({this.bookName});
  final String? bookName;

  @override
  State<_AddDeviceDialog> createState() => _AddDeviceDialogState();
}

class _AddDeviceDialogState extends State<_AddDeviceDialog> {
  final _id = TextEditingController();
  final _name = TextEditingController();
  String? _idError;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _id.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final m = NdL.m;
    final id = _id.text.replaceAll(' ', '').trim();
    if (id.isEmpty) {
      setState(() => _idError = m.abIdRequired);
      return;
    }
    final ab = gFFI.abModel;
    if (ab.idContainByCurrent(id)) {
      setState(() => _idError = m.abAlreadyThere);
      return;
    }
    if (ab.isCurrentAbFull(true)) return;
    setState(() {
      _busy = true;
      _idError = null;
      _error = null;
    });
    final err = await ab.addIdToCurrent(id, _name.text.trim(), '', [], '');
    if (!mounted) return;
    final pushError = ab.currentAbPushError.value;
    if (err != null || pushError.isNotEmpty) {
      setState(() {
        _busy = false;
        _error = NdStrings.fill(m.abAddFailed, {'error': err ?? pushError});
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: NdAddDeviceView(
        id: _id,
        name: _name,
        idError: _idError,
        error: _error,
        busy: _busy,
        bookName: widget.bookName,
        onAdd: _add,
        onCancel: () => Navigator.of(context).pop(),
      ),
    );
  }
}
