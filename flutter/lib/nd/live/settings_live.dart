import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/login.dart' show loginDialog;
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/desktop_home_page.dart' show setPasswordDialog;
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart'
    show SettingsTabKey, changeSocks5Proxy;
import 'package:flutter_hbb/desktop/widgets/update_progress.dart' show handleUpdate;
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../l10n.dart';
import 'first_run_live.dart' show ndLockedText, ndServersLockedText;
import '../pages/connection_screen.dart' show NdPerm;
import '../pages/settings_screen.dart';
import 'live_common.dart';

/// Built-in servers of the NeoDesk build (shown when no custom value is set).
const ndBuiltInIdServer = 'rs.neomax.az';
const ndSourceUrl = 'https://github.com/NeomaxTech/neodesk';
const ndPrivacyUrl = 'https://desk.neomax.az/privacy';

const _permOptions = {
  NdPerm.control: kOptionEnableKeyboard,
  NdPerm.clipboard: kOptionEnableClipboard,
  NdPerm.files: kOptionEnableFileTransfer,
  NdPerm.audio: kOptionEnableAudio,
};

/// Our section for an upstream settings tab key.
NdSettingsTab ndSettingsTabFor(SettingsTabKey k) => switch (k) {
      SettingsTabKey.safety => NdSettingsTab.security,
      SettingsTabKey.network => NdSettingsTab.network,
      SettingsTabKey.account => NdSettingsTab.account,
      SettingsTabKey.about => NdSettingsTab.about,
      _ => NdSettingsTab.general,
    };

/// Settings page fed by the client's options. Used in the home window's nav
/// and as the upstream settings tab.
class NdSettingsLive extends StatefulWidget {
  const NdSettingsLive({super.key, this.initialTab, this.externalTab, this.showTitle = true});

  final NdSettingsTab? initialTab;

  /// Upstream's selected settings tab (DesktopSettingPage.switch2page).
  final Rx<SettingsTabKey>? externalTab;
  final bool showTitle;

  @override
  State<NdSettingsLive> createState() => _NdSettingsLiveState();
}

class _NdSettingsLiveState extends State<NdSettingsLive> {
  late NdSettingsTab _tab = widget.initialTab ?? NdSettingsTab.general;
  List<NdLanguage> _languages = const [];
  String _version = '';
  String _apiServer = '';
  String _proxy = '';
  bool _permanentSet = false;
  Timer? _refresh;
  Worker? _externalWorker;

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    _load();
    // The proxy and password dialogs are upstream's and report nothing back:
    // re-read the cheap values while the page is open.
    _refresh = Timer.periodic(const Duration(seconds: 2), (_) => _loadVolatile());
    final ext = widget.externalTab;
    if (ext != null) {
      _externalWorker = ever<SettingsTabKey>(ext, (k) {
        if (mounted) setState(() => _tab = ndSettingsTabFor(k));
      });
    }
  }

  @override
  void dispose() {
    _refresh?.cancel();
    _externalWorker?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final langsJson = await bind.mainGetLangs();
    final version = await bind.mainGetVersion();
    final langs = <NdLanguage>[NdLanguage(defaultOptionLang, NdL.s.langSystem)];
    try {
      for (final v in jsonDecode(langsJson) as List<dynamic>) {
        final code = v[0] as String;
        // NeoDesk ships Russian, Azerbaijani and English first; the rest of
        // upstream's languages stay available below them.
        langs.add(NdLanguage(code, v[1] as String));
      }
    } catch (_) {}
    const first = ['ru', 'az', 'en'];
    langs.sort((a, b) {
      int rank(NdLanguage l) {
        if (l.code == defaultOptionLang) return -1;
        final i = first.indexOf(l.code);
        return i < 0 ? first.length : i;
      }

      return rank(a).compareTo(rank(b));
    });
    if (!mounted) return;
    setState(() {
      _languages = langs;
      _version = version;
    });
    await _loadVolatile();
  }

  Future<void> _loadVolatile() async {
    final api = await bind.mainGetApiServer();
    final socks = await bind.mainGetSocks();
    final permanent = await bind.mainGetCommon(key: 'permanent-password-set');
    if (!mounted) return;
    final proxy = socks.isNotEmpty ? socks[0] : '';
    final permanentSet = permanent == 'true';
    if (api != _apiServer || proxy != _proxy || permanentSet != _permanentSet) {
      setState(() {
        _apiServer = api;
        _proxy = proxy;
        _permanentSet = permanentSet;
      });
    }
  }

  String _platform() {
    final os = Platform.isWindows
        ? 'Windows'
        : Platform.isMacOS
        ? 'macOS'
        : Platform.isLinux
        ? 'Linux'
        : Platform.operatingSystem;
    // Platform.version ends with: on "windows_x64".
    final v = Platform.version;
    final arch = v.contains('arm64')
        ? 'arm64'
        : v.contains('x64')
        ? 'x64'
        : v.contains('ia32')
        ? 'x86'
        : '';
    return arch.isEmpty ? os : '$os $arch';
  }

  List<NdSettingsTab> get _tabs => [
    NdSettingsTab.general,
    if (!bind.isOutgoingOnly() && !bind.isDisableSettings()) NdSettingsTab.security,
    if (!bind.isDisableSettings()) NdSettingsTab.network,
    if (!bind.isDisableAccount()) NdSettingsTab.account,
    NdSettingsTab.about,
  ];

  bool _fixed(String key) => isOptionFixed(key) == true;

  Future<void> _setUnattended(bool on) async {
    final model = gFFI.serverModel;
    Future<void> apply() async {
      await model.setVerificationMethod(on ? kUseBothPasswords : kUseTemporaryPassword);
      await model.updatePasswordModel();
      await _loadVolatile();
    }

    if (on && !_permanentSet) {
      setPasswordDialog(notEmptyCallback: apply);
    } else {
      await apply();
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = gFFI.serverModel;
    return AnimatedBuilder(
      animation: model,
      builder: (context, _) => Obx(() {
        final server = ndServerState();
        final updateUrl = stateGlobal.updateUrl.value;
        final user = gFFI.userModel;
        final signedIn = user.userName.value.isNotEmpty;
        final unattended = model.verificationMethod != kUseTemporaryPassword;
        final lang = bind.mainGetLocalOption(key: kCommConfKeyLang);
        final idServer = bind.mainGetOptionSync(key: 'custom-rendezvous-server');
        final relay = bind.mainGetOptionSync(key: 'relay-server');
        final key = bind.mainGetOptionSync(key: 'key');
        final builtIn = NdL.s.builtIn;
        return NdSettingsView(
          tab: _tab,
          tabs: _tabs,
          showTitle: widget.showTitle,
          onTab: (t) => setState(() => _tab = t),
          language: _languages.any((l) => l.code == lang) ? lang : defaultOptionLang,
          languages: _languages.isEmpty
              ? [NdLanguage(defaultOptionLang, NdL.s.langSystem)]
              : _languages,
          onLanguage: _fixed(kCommConfKeyLang)
              ? (_) {}
              : (code) async {
                  await bind.mainSetLocalOption(key: kCommConfKeyLang, value: code);
                  reloadAllWindows();
                  bind.mainChangeLanguage(lang: code);
                },
          theme: MyTheme.getThemeModePreference(),
          onTheme: (mode) async {
            await MyTheme.changeDarkMode(mode);
            if (mounted) setState(() {});
          },
          version: _version,
          platform: _platform(),
          updateAvailable: updateUrl.isNotEmpty,
          onCheckUpdate: () => bind.mainGetSoftwareUpdateUrl(),
          onUpdate: updateUrl.isEmpty
              ? null
              : () {
                  if ((Platform.isWindows || Platform.isMacOS) && bind.mainIsInstalled()) {
                    handleUpdate(updateUrl);
                  } else {
                    launchUrlString('https://desk.neomax.az/');
                  }
                },
          unattended: unattended,
          onUnattended: _fixed(kOptionVerificationMethod) ? null : _setUnattended,
          hasPermanentPassword: _permanentSet,
          onChangePassword: isChangePermanentPasswordDisabled()
              ? null
              : () => setPasswordDialog(notEmptyCallback: () => _loadVolatile()),
          defaults: {
            for (final e in _permOptions.entries)
              e.key: option2bool(e.value, bind.mainGetOptionSync(key: e.value)),
          },
          onDefaultChanged: (perm, v) async {
            final key = _permOptions[perm];
            if (key == null || _fixed(key)) return;
            await bind.mainSetOption(key: key, value: bool2option(key, v));
            if (mounted) setState(() {});
          },
          servers: [
            NdServerField(
              NdL.s.idServer,
              idServer.isNotEmpty ? idServer : '$ndBuiltInIdServer ($builtIn)',
            ),
            NdServerField(
              NdL.s.relayServer,
              relay.isNotEmpty ? relay : '$ndBuiltInIdServer ($builtIn)',
            ),
            NdServerField(NdL.s.apiServer, _apiServer),
            NdServerField(NdL.s.serverKey, key.isNotEmpty ? _shortKey(key) : builtIn),
          ],
          server: server,
          proxy: _proxy,
          onProxy: _fixed('proxy-url') ? null : () => changeSocks5Proxy(),
          lockedNote: ndLockedText(),
          languageLocked: _fixed(kCommConfKeyLang),
          unattendedLocked: _fixed(kOptionVerificationMethod),
          proxyLocked: _fixed('proxy-url'),
          lockedPerms: {
            for (final e in _permOptions.entries)
              if (_fixed(e.value)) e.key,
          },
          serversNote: ndServersLockedText(),
          accountName: signedIn ? user.displayNameOrUserName : null,
          accountEmail: signedIn && user.displayName.value.trim().isNotEmpty
              ? user.userName.value
              : null,
          onSignIn: () => loginDialog(),
          onSignOut: () => user.logOut(),
          onSource: () => launchUrlString(ndSourceUrl),
          onLicenses: () => showLicensePage(
            context: context,
            applicationName: 'Neo Desk',
            applicationVersion: _version,
          ),
          onPrivacy: () => launchUrlString(ndPrivacyUrl),
        );
      }),
    );
  }

  static String _shortKey(String k) =>
      k.length <= 12 ? k : '${k.substring(0, 4)}…${k.substring(k.length - 4)}';
}
