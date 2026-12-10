import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'main_screen.dart' show NdServerState;
import 'mobile_consent_screen.dart' show NdAvatar;
import 'mobile_shell.dart';

/// Image quality for outgoing sessions, as upstream stores it.
enum NdQuality { sharp, normal, fast }

/// Settings on the phone: account, connecting to computers, access to this
/// phone, appearance, server and about.
class NdMobileSettingsView extends StatelessWidget {
  const NdMobileSettingsView({
    super.key,
    required this.server,
    required this.serverHost,
    required this.theme,
    required this.language,
    required this.version,
    required this.onPrivacy,
    required this.onSource,
    required this.onLicenses,
    this.accountName,
    this.accountSub,
    this.onSignIn,
    this.onSignOut,
    this.showConnect = true,
    this.quality,
    this.onQuality,
    this.awake = false,
    this.onAwake,
    this.saveCellular,
    this.onSaveCellular,
    this.bubble,
    this.onBubble,
    this.chatNotif,
    this.onChatNotif,
    this.lockedNote,
    this.showShare = true,
    this.permsGranted = 0,
    this.permsTotal = 3,
    this.onPerms,
    this.background,
    this.onBackgroundFix,
    this.who,
    this.whoLocked = false,
    this.onTheme,
    this.onLanguage,
    this.onServerChange,
    this.buildDate = '',
    this.onMore,
    this.lock,
    this.onLock,
    this.hideRecents,
    this.onHideRecents,
  });

  /// Null when signed out.
  final String? accountName;

  /// App lock and hiding from recents; null hides the row (not Android).
  final bool? lock;
  final ValueChanged<bool>? onLock;
  final bool? hideRecents;
  final ValueChanged<bool>? onHideRecents;
  final String? accountSub;
  final VoidCallback? onSignIn;
  final VoidCallback? onSignOut;

  final bool showConnect;

  /// Null when a custom quality is set.
  final NdQuality? quality;

  /// Null when the build fixes it.
  final ValueChanged<NdQuality>? onQuality;
  final bool awake;
  final ValueChanged<bool>? onAwake;

  /// Cap video on a cellular network; null hides the row (not Android).
  final bool? saveCellular;
  final ValueChanged<bool>? onSaveCellular;

  /// Technician's messages over other apps; null hides the row.
  final bool? bubble;
  final ValueChanged<bool>? onBubble;

  /// Chat notifications with a reply field; null hides the row.
  final bool? chatNotif;
  final ValueChanged<bool>? onChatNotif;

  /// Note beside settings the build fixes; "Задано в сборке" when null.
  final String? lockedNote;

  final bool showShare;
  final int permsGranted;
  final int permsTotal;
  final VoidCallback? onPerms;

  /// True when battery saving leaves us alone; null hides the row.
  final bool? background;
  final VoidCallback? onBackgroundFix;

  /// Who may connect, in words; null hides the row.
  final String? who;
  final bool whoLocked;

  final ThemeMode theme;
  final ValueChanged<ThemeMode>? onTheme;
  final String language;
  final VoidCallback? onLanguage;

  final NdServerState server;
  final String serverHost;

  /// Null when the build fixes the server.
  final VoidCallback? onServerChange;

  final String version;
  final String buildDate;
  final VoidCallback onPrivacy;
  final VoidCallback onSource;
  final VoidCallback onLicenses;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final s = NdL.s;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      Semantics(
        header: true,
        child: Text(mo.setTitle, style: NdText.title.copyWith(fontSize: 24, height: 32 / 24, color: c.ink)),
      ),
      const SizedBox(height: 14),
      _account(c, mo, s),
      if (lock != null || hideRecents != null) ...[
        _Heading(mo.setSafeTitle),
        NdMobileCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (lock != null) _SwitchRow(title: mo.setLock, why: mo.setLockWhy, value: lock!, onChanged: onLock),
            if (lock != null && hideRecents != null) _Divider(c),
            if (hideRecents != null)
              _SwitchRow(title: mo.setHide, why: mo.setHideWhy, value: hideRecents!, onChanged: onHideRecents),
          ]),
        ),
      ],
      if (showConnect) ...[
        _Heading(mo.setConnTitle),
        NdMobileCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(mo.setQuality, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
                const SizedBox(height: 10),
                _Choice<NdQuality>(
                  label: mo.setQuality,
                  value: quality,
                  onChanged: onQuality,
                  items: [
                    (NdQuality.sharp, mo.setQualitySharp),
                    (NdQuality.normal, mo.setQualityNormal),
                    (NdQuality.fast, mo.setQualityFast),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  switch (quality) {
                    NdQuality.sharp => mo.setQualitySharpHint,
                    NdQuality.normal => mo.setQualityNormalHint,
                    NdQuality.fast => mo.setQualityFastHint,
                    null => mo.setQualityCustomHint,
                  },
                  style: NdText.caption.copyWith(color: c.muted),
                ),
                if (onQuality == null) ...[
                  const SizedBox(height: 6),
                  NdLockedNote(lockedNote ?? mo.setLocked),
                ],
              ]),
            ),
            _Divider(c),
            _SwitchRow(title: mo.setAwake, why: mo.setAwakeWhy, value: awake, onChanged: onAwake),
            if (saveCellular != null) ...[
              _Divider(c),
              _SwitchRow(title: mo.setCell, why: mo.setCellWhy, value: saveCellular!, onChanged: onSaveCellular),
            ],
          ]),
        ),
      ],
      if (showShare) ...[
        _Heading(mo.setShareTitle),
        NdMobileCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _LinkRow(
              title: mo.setPerms,
              value: NdStrings.fill(mo.setPermsCount, {'n': '$permsGranted', 'total': '$permsTotal'}),
              warn: permsGranted < permsTotal,
              onTap: onPerms,
            ),
            if (background != null) ...[
              _Divider(c),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 4, children: [
                    Text(mo.setBg, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
                    _Badge(text: background! ? mo.setBgFree : mo.setBgLimited, good: background!),
                  ]),
                  const SizedBox(height: 4),
                  Text(background! ? mo.setBgFreeWhy : mo.setBgLimitedWhy,
                      style: NdText.caption.copyWith(color: c.muted)),
                  if (!background! && onBackgroundFix != null) ...[
                    const SizedBox(height: 10),
                    NdButton(
                      label: mo.setBgFix,
                      variant: NdButtonVariant.secondary,
                      size: NdButtonSize.small,
                      onPressed: onBackgroundFix,
                    ),
                  ],
                ]),
              ),
            ],
            _Divider(c),
            _TextRow(title: mo.setNotif, text: mo.setNotifWhy),
            if (chatNotif != null) ...[
              _Divider(c),
              _SwitchRow(title: mo.setChatNotif, why: mo.setChatNotifWhy, value: chatNotif!, onChanged: onChatNotif),
            ],
            if (bubble != null) ...[
              _Divider(c),
              _SwitchRow(title: mo.setBubble, why: mo.setBubbleWhy, value: bubble!, onChanged: onBubble),
            ],
            if (who != null) ...[
              _Divider(c),
              _TextRow(
                title: mo.setWho,
                text: whoLocked ? who! : '${who!} ${mo.setWhoChange}',
                locked: whoLocked ? (lockedNote ?? mo.setLocked) : null,
              ),
            ],
          ]),
        ),
      ],
      _Heading(s.appearance),
      NdMobileCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(mo.setTheme, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              _Choice<ThemeMode>(
                label: mo.setTheme,
                value: theme,
                onChanged: onTheme,
                items: [
                  (ThemeMode.system, s.themeSystem),
                  (ThemeMode.light, s.themeLight),
                  (ThemeMode.dark, s.themeDark),
                ],
              ),
            ]),
          ),
          _Divider(c),
          _LinkRow(title: s.language, value: language, onTap: onLanguage),
        ]),
      ),
      _Heading(mo.setServer),
      NdMobileCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          NdStatusBadge(
            status: server == NdServerState.online ? NdStatus.online : NdStatus.offline,
            label: switch (server) {
              NdServerState.online => s.serverOnline,
              NdServerState.connecting => s.serverConnecting,
              _ => s.serverOffline,
            },
          ),
          const SizedBox(height: 8),
          Text(serverHost, style: NdText.data.copyWith(color: c.ink)),
          const SizedBox(height: 8),
          if (onServerChange != null)
            NdButton(
              label: mo.setServerChange,
              variant: NdButtonVariant.secondary,
              size: NdButtonSize.small,
              onPressed: onServerChange,
            )
          else
            NdLockedNote(lockedNote ?? mo.setLocked),
        ]),
      ),
      _Heading(mo.setAbout),
      NdMobileCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(version.isEmpty ? 'Neo Desk' : 'Neo Desk $version',
                  style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
              if (buildDate.isNotEmpty)
                Text(NdStrings.fill(mo.setBuild, {'date': buildDate}),
                    style: NdText.caption.copyWith(color: c.muted)),
              const SizedBox(height: 8),
              Text(s.aboutText, style: NdText.caption.copyWith(color: c.muted)),
            ]),
          ),
          _Divider(c),
          _LinkRow(title: s.privacy, onTap: onPrivacy, external: true),
          _Divider(c),
          _LinkRow(title: s.sourceCode, onTap: onSource, external: true),
          _Divider(c),
          _LinkRow(title: s.licenses, onTap: onLicenses),
        ]),
      ),
      if (onMore != null) ...[
        const SizedBox(height: 16),
        NdMobileCard(child: _LinkRow(title: mo.setMore, value: mo.setMoreWhy, onTap: onMore, stacked: true)),
      ],
      if (onSignOut != null) ...[
        const SizedBox(height: 16),
        NdButton(
          label: s.signOut,
          icon: Icons.logout_rounded,
          variant: NdButtonVariant.secondary,
          size: NdButtonSize.large,
          expand: true,
          onPressed: onSignOut,
        ),
      ],
    ]);
  }

  Widget _account(NdColors c, NdMobileStrings mo, NdStrings s) {
    final signedIn = accountName != null;
    return NdMobileCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          if (signedIn)
            NdAvatar(accountName!, size: 44)
          else
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: c.lineSoft, shape: BoxShape.circle),
              child: Icon(Icons.person_outline_rounded, color: c.muted),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(signedIn ? accountName! : mo.setSignedOut,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
              Text(signedIn ? (accountSub ?? mo.setSignedIn) : s.accountWhy,
                  style: NdText.caption.copyWith(color: c.muted)),
            ]),
          ),
        ]),
        if (!signedIn && onSignIn != null) ...[
          const SizedBox(height: 12),
          NdButton(label: s.signIn, size: NdButtonSize.medium, expand: true, onPressed: onSignIn),
        ],
      ]),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Semantics(header: true, child: Text(text, style: NdText.heading.copyWith(color: c.ink))),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider(this.c);
  final NdColors c;

  @override
  Widget build(BuildContext context) => Container(height: 1, color: c.lineSoft);
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.good});
  final String text;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      decoration: BoxDecoration(
        color: good ? c.brandTint : c.signal.withAlpha(0x33),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text,
          style: NdText.label.copyWith(color: good ? c.brand : c.ink, fontWeight: FontWeight.w600)),
    );
  }
}

class _TextRow extends StatelessWidget {
  const _TextRow({required this.title, required this.text, this.locked});
  final String title;
  final String text;
  final String? locked;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(text, style: NdText.caption.copyWith(color: c.muted)),
        if (locked != null) ...[
          const SizedBox(height: 6),
          NdLockedNote(locked!),
        ],
      ]),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.title,
    required this.onTap,
    this.value,
    this.warn = false,
    this.external = false,
    this.stacked = false,
  });

  final String title;
  final String? value;
  final bool warn;
  final bool external;

  /// Value under the title instead of on the right.
  final bool stacked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final valueText = value == null
        ? null
        : Text(value!,
            maxLines: stacked ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: NdText.caption.copyWith(
              color: warn ? c.ink : c.muted,
              fontWeight: warn ? FontWeight.w600 : FontWeight.w400,
            ));
    return Semantics(
      button: onTap != null,
      label: value == null ? title : '$title, $value',
      excludeSemantics: true,
      child: NdPressable(
        onTap: onTap,
        scale: false,
        builder: (context, _) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(children: [
              Expanded(
                child: stacked
                    ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(title, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
                        if (valueText != null) valueText,
                      ])
                    : Text(title, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
              ),
              if (!stacked && valueText != null) ...[
                const SizedBox(width: 8),
                if (warn) ...[
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: c.signal, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                ],
                ConstrainedBox(constraints: const BoxConstraints(maxWidth: 170), child: valueText),
              ],
              if (onTap != null) ...[
                const SizedBox(width: 4),
                Icon(external ? Icons.open_in_new_rounded : Icons.chevron_right_rounded,
                    size: external ? 18 : 20, color: c.muted),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.title, required this.why, required this.value, required this.onChanged});
  final String title;
  final String why;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: title,
      hint: why,
      excludeSemantics: true,
      child: NdPressable(
        onTap: enabled ? () => onChanged!(!value) : null,
        scale: false,
        builder: (context, states) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(why, style: NdText.caption.copyWith(color: c.muted)),
              ]),
            ),
            const SizedBox(width: 12),
            ndWithFocusRing(
              focused: states.contains(WidgetState.focused),
              c: c,
              radius: 16,
              child: NdSwitchTrack(value: value, enabled: enabled),
            ),
          ]),
        ),
      ),
    );
  }
}

/// The 52×32 switch from the phone canvases.
class NdSwitchTrack extends StatelessWidget {
  const NdSwitchTrack({super.key, required this.value, this.enabled = true});
  final bool value;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final on = enabled ? c.brand : c.muted;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: NdMotion.enter,
      width: 52,
      height: 32,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: value ? on : c.line, borderRadius: BorderRadius.circular(16)),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 200),
        curve: NdMotion.enter,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(color: c.surfaceRaised, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// Full-width segmented choice on a raised track; nothing selected is allowed.
class _Choice<T> extends StatelessWidget {
  const _Choice({required this.label, required this.value, required this.items, required this.onChanged});
  final String label;
  final T? value;
  final List<(T, String)> items;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Semantics(
      label: label,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: c.lineSoft, borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(child: _seg(c, items[i])),
          ],
        ]),
      ),
    );
  }

  Widget _seg(NdColors c, (T, String) item) {
    final on = item.$1 == value;
    return Semantics(
      selected: on,
      inMutuallyExclusiveGroup: true,
      button: true,
      enabled: onChanged != null,
      label: item.$2,
      excludeSemantics: true,
      child: NdPressable(
        onTap: onChanged == null ? null : () => onChanged!(item.$1),
        scale: false,
        builder: (context, states) => ndWithFocusRing(
          focused: states.contains(WidgetState.focused),
          c: c,
          radius: 8,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 36,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: on ? c.surfaceRaised : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              boxShadow: on ? const [BoxShadow(color: Color(0x1F000000), blurRadius: 2, offset: Offset(0, 1))] : null,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(item.$2,
                  maxLines: 1,
                  style: NdText.body.copyWith(
                    fontSize: 14,
                    color: on ? c.ink : c.muted,
                    fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                  )),
            ),
          ),
        ),
      ),
    );
  }
}

/// Language list in a bottom sheet.
class NdMobileLanguageSheet extends StatelessWidget {
  const NdMobileLanguageSheet({super.key, required this.languages, required this.value, required this.onPick});
  final List<(String, String)> languages;
  final String value;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Material(
      color: c.surfaceRaised,
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Semantics(header: true, child: Text(NdL.s.language, style: NdText.heading.copyWith(color: c.ink))),
          ),
          Flexible(
            child: ListView(shrinkWrap: true, padding: const EdgeInsets.only(bottom: 12), children: [
              for (final l in languages)
                Semantics(
                  selected: l.$1 == value,
                  inMutuallyExclusiveGroup: true,
                  button: true,
                  label: l.$2,
                  excludeSemantics: true,
                  child: NdPressable(
                    onTap: () => onPick(l.$1),
                    scale: false,
                    builder: (context, _) => Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      color: l.$1 == value ? c.select : Colors.transparent,
                      child: Row(children: [
                        Expanded(
                          child: Text(l.$2,
                              style: NdText.body.copyWith(
                                color: c.ink,
                                fontWeight: l.$1 == value ? FontWeight.w600 : FontWeight.w400,
                              )),
                        ),
                        if (l.$1 == value) Icon(Icons.check_rounded, size: 20, color: c.brand),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
