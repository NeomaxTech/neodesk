import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/login.dart' show loginDialog;
import 'package:flutter_hbb/mobile/pages/home_page.dart' show PageShape;
import 'package:flutter_hbb/models/ab_model.dart' show ForcePullAb;
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';

import '../l10n.dart';
import '../models/history_store.dart';
import '../pages/address_book_screen.dart' show NdAbDevice;
import '../pages/history_screen.dart';
import '../pages/mobile_address_book_screen.dart';
import '../pages/mobile_history_screen.dart';
import '../pages/mobile_main_screen.dart';
import '../widgets/widgets.dart';
import 'first_run_live.dart' show ndBuildOrg;
import 'live_common.dart';

String _peerName(Peer p) =>
    p.alias.isNotEmpty ? p.alias : (p.hostname.isNotEmpty ? p.hostname : ndFormatId(p.id));

/// Queries online state of [ids] now and every 30 s while [active].
class _Onlines {
  _Onlines(this.ids);
  final List<String> Function() ids;
  Timer? _t;

  void start() {
    _query();
    _t = Timer.periodic(const Duration(seconds: 30), (_) => _query());
  }

  void _query() {
    final list = ids().take(100).toList();
    if (list.isNotEmpty) bind.queryOnlines(ids: list);
  }

  void poke() => _query();

  void stop() => _t?.cancel();
}

/// The Connect tab of the phone app (replaces upstream's ConnectionPage).
class NdMobileConnectPage extends StatefulWidget implements PageShape {
  NdMobileConnectPage({super.key});

  @override
  final String title = NdL.mo.navConnect;
  @override
  final Widget icon = const Icon(Icons.desktop_windows_outlined);
  @override
  final List<Widget> appBarActions = const [];

  @override
  State<NdMobileConnectPage> createState() => _NdMobileConnectPageState();
}

class _NdMobileConnectPageState extends State<NdMobileConnectPage> {
  final _id = TextEditingController();
  NdMobileDevicesTab _tab = NdMobileDevicesTab.recent;
  bool _editing = false;
  List<String> _favs = [];
  late final _onlines = _Onlines(() => [
        ...gFFI.recentPeersModel.peers.map((p) => p.id),
        ..._favs,
      ]);
  final String? _org = ndBuildOrg()?.name;
  int _lastCount = -1;

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    bind.mainLoadRecentPeers();
    bind.mainLoadFavPeers();
    _loadFavs();
    gFFI.recentPeersModel.addListener(_changed);
    gFFI.favoritePeersModel.addListener(_changed);
    _onlines.start();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final last = await bind.mainGetLastRemoteId();
      if (mounted && _id.text.isEmpty && last.isNotEmpty) _id.text = ndFormatId(last);
    });
  }

  @override
  void dispose() {
    gFFI.recentPeersModel.removeListener(_changed);
    gFFI.favoritePeersModel.removeListener(_changed);
    _onlines.stop();
    _id.dispose();
    super.dispose();
  }

  void _changed() {
    final n = gFFI.recentPeersModel.peers.length + gFFI.favoritePeersModel.peers.length;
    if (n != _lastCount) {
      _lastCount = n;
      _onlines.poke();
    }
    if (mounted) setState(() {});
  }

  Future<void> _loadFavs() async {
    final favs = await bind.mainGetFav();
    if (mounted) setState(() => _favs = favs.toList());
  }

  Future<void> _storeFavs(List<String> favs) async {
    setState(() => _favs = favs);
    await bind.mainStoreFav(favs: favs);
    bind.mainLoadFavPeers();
  }

  void _setFavorite(String id, bool on) {
    final f = _favs.where((x) => x != id).toList();
    if (on) f.add(id);
    _storeFavs(f);
  }

  void _move(String id, int delta) {
    final i = _favs.indexOf(id);
    final j = i + delta;
    if (i < 0 || j < 0 || j >= _favs.length) return;
    final f = [..._favs];
    f[i] = f[j];
    f[j] = id;
    _storeFavs(f);
  }

  NdAbDevice _device(Peer p) => NdAbDevice(
        id: p.id,
        name: _peerName(p),
        status: p.online ? NdStatus.online : NdStatus.offline,
        system: p.platform.isEmpty ? null : p.platform,
        favorite: _favs.contains(p.id),
      );

  List<NdAbDevice> _favorites() {
    final known = <String, Peer>{
      for (final p in gFFI.recentPeersModel.peers) p.id: p,
      for (final p in gFFI.favoritePeersModel.peers) p.id: p,
    };
    return [
      for (final id in _favs)
        known[id] != null
            ? _device(known[id]!)
            : NdAbDevice(id: id, name: ndFormatId(id), status: NdStatus.offline, favorite: true),
    ];
  }

  void _open(String id) => connect(context, id);

  @override
  Widget build(BuildContext context) {
    final abOn = !(bind.isDisableAb() || bind.isDisableAccount());
    return SafeArea(
      bottom: false,
      child: NdMobileMainView(
        idController: _id,
        onConnect: _open,
        org: _org,
        tab: _tab,
        onTab: (t) => setState(() {
          _tab = t;
          _editing = false;
        }),
        recent: [for (final p in gFFI.recentPeersModel.peers) _device(p)],
        favorites: _favorites(),
        onOpen: _open,
        onFavorite: _setFavorite,
        editing: _editing,
        onEdit: () => setState(() => _editing = !_editing),
        onMove: _move,
        onAddressBook: abOn
            ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NdMobileAddressBookLive()))
            : null,
        onHistory: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NdMobileHistoryLive())),
      ),
    );
  }
}

/// The company address book on the phone.
class NdMobileAddressBookLive extends StatefulWidget {
  const NdMobileAddressBookLive({super.key});

  @override
  State<NdMobileAddressBookLive> createState() => _NdMobileAddressBookLiveState();
}

class _NdMobileAddressBookLiveState extends State<NdMobileAddressBookLive> {
  final _query = TextEditingController();
  NdMobileAbFilter _filter = NdMobileAbFilter.all;
  String? _open;
  Set<String> _favs = {};
  String? _notice;
  Worker? _account;
  late final _onlines = _Onlines(() => gFFI.abModel.peersModel.peers.map((p) => p.id).toList());
  final String? _org = ndBuildOrg()?.name;
  int _lastCount = -1;

  bool get _signedIn => gFFI.userModel.userName.value.isNotEmpty;

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    _pull();
    _loadFavs();
    gFFI.abModel.peersModel.addListener(_changed);
    _onlines.start();
    _account = ever<String>(gFFI.userModel.userName, (_) => _pull());
  }

  @override
  void dispose() {
    gFFI.abModel.peersModel.removeListener(_changed);
    _onlines.stop();
    _account?.dispose();
    _query.dispose();
    super.dispose();
  }

  void _pull() {
    if (_signedIn) gFFI.abModel.pullAb(force: ForcePullAb.listAndCurrent, quiet: false);
  }

  void _changed() {
    final n = gFFI.abModel.peersModel.peers.length;
    if (n != _lastCount) {
      _lastCount = n;
      _onlines.poke();
    }
    if (mounted) setState(() {});
  }

  Future<void> _loadFavs() async {
    final favs = await bind.mainGetFav();
    if (mounted) setState(() => _favs = favs.toSet());
  }

  Future<void> _setFavorite(String id, bool on) async {
    final favs = (await bind.mainGetFav()).where((x) => x != id).toList();
    if (on) favs.add(id);
    await bind.mainStoreFav(favs: favs);
    bind.mainLoadFavPeers();
    if (mounted) setState(() => _favs = favs.toSet());
  }

  Future<void> _add() async {
    final added = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddDeviceSheet(),
    );
    if (added != null && mounted) {
      setState(() => _notice = NdStrings.fill(NdL.mo.abAdded, {'name': added}));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          final ab = gFFI.abModel;
          final signedIn = gFFI.userModel.userName.value.isNotEmpty;
          final loading = ab.currentAbLoading.value;
          final error = ab.abPullError.value;
          // Read the Rx first: Obx needs it even when the peers are empty.
          ab.currentName.value;
          return NdMobileAddressBookView(
            devices: [
              for (final p in ab.peersModel.peers)
                NdAbDevice(
                  id: p.id,
                  name: _peerName(p),
                  status: p.online ? NdStatus.online : NdStatus.offline,
                  client: p.tags.isEmpty ? null : '${p.tags.first}',
                  system: p.platform.isEmpty ? null : p.platform,
                  favorite: _favs.contains(p.id),
                ),
            ],
            query: _query,
            filter: _filter,
            onFilter: (f) => setState(() => _filter = f),
            onBack: () => Navigator.of(context).maybePop(),
            onConnect: (id) => connect(context, id),
            onFavorite: _setFavorite,
            expanded: _open,
            onExpand: (id) => setState(() => _open = id),
            org: _org,
            onAdd: signedIn && ab.current.canWrite() ? _add : null,
            notice: _notice,
            loading: loading,
            error: error.isEmpty ? null : error,
            onRetry: _pull,
            signedOut: !signedIn,
            onSignIn: loginDialog,
          );
        }),
      ),
    );
  }
}

class _AddDeviceSheet extends StatefulWidget {
  const _AddDeviceSheet();

  @override
  State<_AddDeviceSheet> createState() => _AddDeviceSheetState();
}

class _AddDeviceSheetState extends State<_AddDeviceSheet> {
  final _id = TextEditingController();
  final _name = TextEditingController();
  String? _client;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _id.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final m = NdL.m;
    final id = ndRawId(_id.text.trim());
    final ab = gFFI.abModel;
    if (ab.idContainByCurrent(id)) {
      setState(() => _error = m.abAlreadyThere);
      return;
    }
    if (ab.isCurrentAbFull(true)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final name = _name.text.trim();
    final err = await ab.addIdToCurrent(id, name, '', [if (_client != null) _client!], '');
    if (!mounted) return;
    final pushError = ab.currentAbPushError.value;
    if (err != null || pushError.isNotEmpty) {
      setState(() {
        _busy = false;
        _error = NdStrings.fill(m.abAddFailed, {'error': err ?? pushError});
      });
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return NdMobileAddDeviceSheet(
      id: _id,
      name: _name,
      clients: [for (final t in gFFI.abModel.currentAbTags) '$t'],
      client: _client,
      onClient: (v) => setState(() => _client = v),
      onAdd: _add,
      onCancel: () => Navigator.of(context).pop(),
      busy: _busy,
      error: _error,
    );
  }
}

/// Session history on the phone, from the sessions this phone recorded.
class NdMobileHistoryLive extends StatefulWidget {
  const NdMobileHistoryLive({super.key});

  @override
  State<NdMobileHistoryLive> createState() => _NdMobileHistoryLiveState();
}

class _NdMobileHistoryLiveState extends State<NdMobileHistoryLive> {
  List<NdHistSession> _sessions = const [];
  bool _loading = true;
  String? _error;
  late NdHistDir _dir = bind.isIncomingOnly() ? NdHistDir.incoming : NdHistDir.outgoing;
  String? _open;
  StreamSubscription<void>? _changes;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    _load();
    _changes = NdHistoryStore.changes().listen((_) => _load());
    _tick = Timer.periodic(const Duration(seconds: 30), (_) => _load());
  }

  @override
  void dispose() {
    _changes?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final now = DateTime.now();
      final lost = NdL.h.histEvLost;
      final records = await NdHistoryStore.loadRecords();
      if (!mounted) return;
      setState(() {
        _sessions = [for (final r in records) r.toSession(now, lostText: lost)];
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: NdMobileHistoryView(
          sessions: _sessions,
          dir: _dir,
          onDir: (d) => setState(() {
            _dir = d;
            _open = null;
          }),
          now: DateTime.now(),
          onBack: () => Navigator.of(context).maybePop(),
          expanded: _open,
          onExpand: (k) => setState(() => _open = k),
          onReconnect: bind.isIncomingOnly()
              ? null
              : (s) => connect(context, s.peerId, isFileTransfer: s.kind == NdHistKind.files),
          showIncoming: isAndroid && !bind.isOutgoingOnly(),
          showOutgoing: !bind.isIncomingOnly(),
          loading: _loading,
          error: _error,
        ),
      ),
    );
  }
}
