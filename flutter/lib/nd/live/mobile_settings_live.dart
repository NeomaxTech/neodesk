import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/login.dart' show loginDialog, logOutConfirmDialog;
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/mobile/pages/home_page.dart' show HomePage, PageShape;
import 'package:flutter_hbb/mobile/pages/settings_page.dart' show SettingsPage;
import 'package:flutter_hbb/mobile/widgets/dialog.dart' show showServerSettings;
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../l10n.dart';
import '../pages/mobile_settings_screen.dart';
import '../widgets/widgets.dart' show NdColors;
import 'live_common.dart';
import 'chat_bubble_live.dart';
import 'first_run_live.dart' show ndLockedText;
import 'phone_guard_live.dart';
import 'traffic_live.dart';
import 'settings_live.dart' show ndBuiltInIdServer, ndPrivacyUrl, ndSourceUrl;

/// Set by the phone's tab frame: opens the My screen tab.
VoidCallback? ndMobileShowShare;

/// Settings tab on the phone. Upstream's full settings stay one tap away
/// under "More settings".
class NdMobileSettingsPage extends StatefulWidget implements PageShape {
  NdMobileSettingsPage({super.key});

  @override
  final title = NdL.mo.navSettings;

  @override
  final icon = const Icon(Icons.tune);

  @override
  final appBarActions = const <Widget>[];

  @override
  State<NdMobileSettingsPage> createState() => _NdMobileSettingsPageState();
}

class _NdMobileSettingsPageState extends State<NdMobileSettingsPage> with WidgetsBindingObserver {
  List<(String, String)> _languages = const [];
  String _version = '';
  String _buildDate = '';
  bool? _background;
  bool _bubble = false;

  Future<void> _loadBubble() async {
    if (!isAndroid) return;
    final on = await NdChatBubble.I.on();
    if (mounted) setState(() => _bubble = on);
  }

  @override
  void initState() {
    super.initState();
    ndInitLocale();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_checkBackground());
      unawaited(_loadBubble());
    }
  }

  Future<void> _load() async {
    final version = await bind.mainGetVersion();
    final date = await bind.mainGetBuildDate();
    final langs = <(String, String)>[(defaultOptionLang, NdL.s.langSystem)];
    try {
      final all = <(String, String)>[
        for (final v in jsonDecode(await bind.mainGetLangs()) as List<dynamic>) (v[0] as String, v[1] as String),
      ];
      const first = ['ru', 'az', 'en'];
      int rank((String, String) l) {
        final i = first.indexOf(l.$1);
        return i < 0 ? first.length : i;
      }

      all.sort((a, b) => rank(a).compareTo(rank(b)));
      langs.addAll(all);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _version = version;
      _buildDate = date.split(' ').first;
      _languages = langs;
    });
    await _checkBackground();
    await _loadBubble();
  }

  Future<void> _checkBackground() async {
    if (!isAndroid || androidVersion < 26 || bind.isOutgoingOnly()) return;
    final free = await AndroidPermissionManager.check(kRequestIgnoreBatteryOptimizations);
    if (mounted && free != _background) setState(() => _background = free);
  }

  Future<void> _fixBackground() async {
    await AndroidPermissionManager.request(kRequestIgnoreBatteryOptimizations);
    await _checkBackground();
  }

  NdQuality? _quality() => switch (bind.mainGetUserDefaultOption(key: kOptionImageQuality)) {
        kRemoteImageQualityBest => NdQuality.sharp,
        kRemoteImageQualityBalanced => NdQuality.normal,
        kRemoteImageQualityLow => NdQuality.fast,
        _ => null,
      };

  Future<void> _setQuality(NdQuality q) async {
    await bind.mainSetUserDefaultOption(
      key: kOptionImageQuality,
      value: switch (q) {
        NdQuality.sharp => kRemoteImageQualityBest,
        NdQuality.normal => kRemoteImageQualityBalanced,
        NdQuality.fast => kRemoteImageQualityLow,
      },
    );
    if (mounted) setState(() {});
  }

  String _who(String approveMode) => switch (approveMode) {
        'click' => NdL.mo.setWhoClick,
        'password' => NdL.mo.setWhoPassword,
        _ => NdL.mo.setWhoBoth,
      };

  String _languageName(String code) {
    for (final l in _languages) {
      if (l.$1 == code) return l.$2;
    }
    return NdL.s.langSystem;
  }

  Future<void> _pickLanguage() async {
    final current = bind.mainGetLocalOption(key: kCommConfKeyLang);
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: NdMobileLanguageSheet(
            languages: _languages,
            value: _languages.any((l) => l.$1 == current) ? current : defaultOptionLang,
            onPick: (code) => Navigator.of(context).pop(code),
          ),
        ),
      ),
    );
    if (picked == null || picked == current) return;
    await bind.mainSetLocalOption(key: kCommConfKeyLang, value: picked);
    HomePage.homeKey.currentState?.refreshPages();
    if (mounted) setState(() {});
  }

  void _more() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(NdL.mo.setMore)),
        body: SettingsPage(),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final model = gFFI.serverModel;
    return ColoredBox(
      color: NdColors.of(context).surface,
      child: SafeArea(
        bottom: false,
        child: AnimatedBuilder(
          animation: model,
          builder: (context, _) => Obx(() {
            final user = gFFI.userModel;
            final signedIn = user.userName.value.isNotEmpty;
            final account = !bind.isDisableAccount();
            final settingsOff = bind.isDisableSettings();
            final serverFixed = settingsOff ||
                bind.mainGetBuildinOption(key: kOptionHideServerSetting) == 'Y' ||
                bind.mainGetBuildinOption(key: kOptionHideNetworkSetting) == 'Y';
            final idServer = bind.mainGetOptionSync(key: 'custom-rendezvous-server');
            final lang = bind.mainGetLocalOption(key: kCommConfKeyLang);
            final perms = [model.mediaOk, model.inputOk, model.fileOk];
            final email = user.displayName.value.trim().isNotEmpty ? user.userName.value : null;
            return NdMobileSettingsView(
              accountName: account && signedIn ? user.displayNameOrUserName : null,
              accountSub: email,
              onSignIn: account ? () => loginDialog() : null,
              onSignOut: account && signedIn ? logOutConfirmDialog : null,
              showConnect: !bind.isIncomingOnly(),
              quality: _quality(),
              onQuality: isOptionFixed(kOptionImageQuality) ? null : _setQuality,
              awake: mainGetLocalBoolOptionSync(kOptionKeepAwakeDuringOutgoingSessions),
              onAwake: (v) async {
                await mainSetLocalBoolOption(kOptionKeepAwakeDuringOutgoingSessions, v);
                if (mounted) setState(() {});
              },
              lockedNote: ndLockedText(),
              chatNotif: isAndroid && !bind.isOutgoingOnly() ? ndChatNotif : null,
              onChatNotif: (v) async {
                await NdChatBubble.I.setNotif(v);
                if (mounted) setState(() {});
              },
              bubble: isAndroid && !bind.isOutgoingOnly() ? _bubble : null,
              onBubble: (v) async {
                await NdChatBubble.I.set(v);
                await _loadBubble();
              },
              saveCellular: isAndroid ? ndSaveCellular : null,
              onSaveCellular: (v) async {
                await bind.mainSetLocalOption(key: ndSaveCellularKey, value: v ? 'Y' : 'N');
                if (mounted) setState(() {});
              },
              lock: isAndroid ? NdPhoneGuard.I.lockOn : null,
              onLock: (v) async {
                await NdPhoneGuard.I.setLock(v);
                if (mounted) setState(() {});
              },
              hideRecents: isAndroid ? NdPhoneGuard.I.hideRecents : null,
              onHideRecents: (v) async {
                await NdPhoneGuard.I.setHideRecents(v);
                if (mounted) setState(() {});
              },
              showShare: isAndroid && !bind.isOutgoingOnly(),
              permsGranted: perms.where((p) => p).length,
              permsTotal: perms.length,
              onPerms: () => ndMobileShowShare?.call(),
              background: _background,
              onBackgroundFix: _fixBackground,
              who: _who(model.approveMode),
              whoLocked: isOptionFixed(kOptionApproveMode),
              theme: MyTheme.getThemeModePreference(),
              onTheme: isOptionFixed(kCommConfKeyTheme)
                  ? null
                  : (mode) async {
                      await MyTheme.changeDarkMode(mode);
                      if (mounted) setState(() {});
                    },
              language: _languageName(lang),
              onLanguage: isOptionFixed(kCommConfKeyLang) || _languages.isEmpty ? null : _pickLanguage,
              server: ndServerState(),
              serverHost: idServer.isNotEmpty ? idServer : ndBuiltInIdServer,
              onServerChange: serverFixed
                  ? null
                  : () => showServerSettings(gFFI.dialogManager, (fn) {
                        if (mounted) setState(fn);
                      }),
              version: _version,
              buildDate: _buildDate,
              onPrivacy: () => launchUrlString(ndPrivacyUrl),
              onSource: () => launchUrlString(ndSourceUrl),
              onLicenses: () => showLicensePage(context: context, applicationName: 'Neo Desk', applicationVersion: _version),
              onMore: settingsOff ? null : _more,
            );
          }),
        ),
      ),
    );
  }
}
