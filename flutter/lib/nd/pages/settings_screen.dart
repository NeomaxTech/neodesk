import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'connection_screen.dart' show NdPerm, ndPermissionItems;
import 'main_screen.dart' show NdServerState;

enum NdSettingsTab { general, security, network, account, about }

class NdLanguage {
  const NdLanguage(this.code, this.name);
  final String code;
  final String name;
}

class NdServerField {
  const NdServerField(this.label, this.value);
  final String label;
  final String value;
}

/// Settings: one page, sections on the left. Pure view; the live adapter
/// reads and writes the client's options.
class NdSettingsView extends StatelessWidget {
  const NdSettingsView({
    super.key,
    required this.tab,
    required this.onTab,
    required this.language,
    required this.languages,
    required this.onLanguage,
    required this.theme,
    required this.onTheme,
    required this.version,
    required this.platform,
    required this.unattended,
    required this.defaults,
    required this.servers,
    required this.server,
    this.updateAvailable = false,
    this.onCheckUpdate,
    this.onUpdate,
    this.onUnattended,
    this.hasPermanentPassword = false,
    this.onChangePassword,
    this.onDefaultChanged,
    this.proxy = '',
    this.onProxy,
    this.lockedNote,
    this.languageLocked = false,
    this.unattendedLocked = false,
    this.proxyLocked = false,
    this.lockedPerms = const {},
    this.serversNote,
    this.accountName,
    this.accountEmail,
    this.onSignIn,
    this.onSignOut,
    this.onSource,
    this.onLicenses,
    this.onPrivacy,
    this.tabs = NdSettingsTab.values,
    this.showTitle = true,
  });

  final NdSettingsTab tab;
  final ValueChanged<NdSettingsTab> onTab;
  final List<NdSettingsTab> tabs;
  final bool showTitle;

  final String language;
  final List<NdLanguage> languages;
  final ValueChanged<String> onLanguage;
  final ThemeMode theme;
  final ValueChanged<ThemeMode> onTheme;
  final String version;
  final String platform;
  final bool updateAvailable;
  final VoidCallback? onCheckUpdate;
  final VoidCallback? onUpdate;

  final bool unattended;
  final ValueChanged<bool>? onUnattended;
  final bool hasPermanentPassword;
  final VoidCallback? onChangePassword;

  /// Defaults for control, clipboard, files and audio.
  final Map<NdPerm, bool> defaults;
  final void Function(NdPerm perm, bool value)? onDefaultChanged;

  final List<NdServerField> servers;
  final NdServerState server;
  final String proxy;
  final VoidCallback? onProxy;

  /// Settings the build fixes show this note ("Задано ТехСервис").
  final String? lockedNote;
  final bool languageLocked;
  final bool unattendedLocked;
  final bool proxyLocked;
  final Set<NdPerm> lockedPerms;

  /// Replaces the note above the server fields (names the MSP).
  final String? serversNote;

  final String? accountName;
  final String? accountEmail;
  final VoidCallback? onSignIn;
  final VoidCallback? onSignOut;

  final VoidCallback? onSource;
  final VoidCallback? onLicenses;
  final VoidCallback? onPrivacy;

  String _tabLabel(NdSettingsTab t) {
    final s = NdL.s;
    return switch (t) {
      NdSettingsTab.general => s.tabGeneral,
      NdSettingsTab.security => s.tabSecurity,
      NdSettingsTab.network => s.tabNetwork,
      NdSettingsTab.account => s.tabAccount,
      NdSettingsTab.about => s.tabAbout,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    final current = tabs.contains(tab) ? tab : tabs.first;
    return ColoredBox(
      color: c.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (showTitle) ...[
            Semantics(
              header: true,
              child: Text(s.settings, style: NdText.title.copyWith(color: c.ink)),
            ),
            const SizedBox(height: 24),
          ],
          LayoutBuilder(builder: (context, box) {
            final tabList = _TabList(
              tabs: tabs,
              selected: current,
              label: _tabLabel,
              onTab: onTab,
              vertical: box.maxWidth >= 640,
            );
            final panel = NdCard(child: _panel(context, current));
            if (box.maxWidth >= 640) {
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 180, child: tabList),
                const SizedBox(width: 24),
                Expanded(child: panel),
              ]);
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              tabList,
              const SizedBox(height: 16),
              panel,
            ]);
          }),
        ]),
      ),
    );
  }

  Widget _panel(BuildContext context, NdSettingsTab t) {
    return AnimatedSwitcher(
      duration: NdMotion.reduced(context) ? Duration.zero : NdMotion.toggleDuration,
      child: KeyedSubtree(
        key: ValueKey(t),
        child: switch (t) {
          NdSettingsTab.general => _general(context),
          NdSettingsTab.security => _security(context),
          NdSettingsTab.network => _network(context),
          NdSettingsTab.account => _account(context),
          NdSettingsTab.about => _about(context),
        },
      ),
    );
  }

  Widget _general(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      NdLabel(s.language),
      const SizedBox(height: 6),
      Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: _Select<String>(
            value: language,
            items: [for (final l in languages) MapEntry(l.code, l.name)],
            onChanged: onLanguage,
            semanticLabel: s.language,
          ),
        ),
      ),
      if (languageLocked && lockedNote != null) ...[
        const SizedBox(height: 6),
        NdLockedNote(lockedNote!),
      ],
      const SizedBox(height: 22),
      NdLabel(s.appearance),
      const SizedBox(height: 6),
      Align(
        alignment: Alignment.centerLeft,
        child: NdSegmented<ThemeMode>(
          segments: [
            NdSegment(ThemeMode.system, s.themeSystem),
            NdSegment(ThemeMode.light, s.themeLight),
            NdSegment(ThemeMode.dark, s.themeDark),
          ],
          value: theme,
          onChanged: onTheme,
        ),
      ),
      const SizedBox(height: 22),
      Divider(height: 1, color: c.lineSoft),
      const SizedBox(height: 18),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.updates, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
              Text(
                updateAvailable ? s.versionAvailable : NdStrings.fill(s.versionLatest, {'v': version}),
                style: NdText.caption.copyWith(color: updateAvailable ? c.brand : c.muted),
              ),
            ]),
          ),
          if (updateAvailable && onUpdate != null)
            NdButton(label: s.update, onPressed: onUpdate)
          else if (onCheckUpdate != null)
            NdButton(label: s.check, variant: NdButtonVariant.secondary, onPressed: onCheckUpdate),
        ],
      ),
    ]);
  }

  Widget _security(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    final permItems = ndPermissionItems();
    const shown = [NdPerm.control, NdPerm.files, NdPerm.clipboard, NdPerm.audio];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      NdPermissionList(
        items: [NdPermission(title: s.unattended, hint: s.unattendedHint, icon: Icons.lock_clock_outlined)],
        values: [unattended],
        onChanged: (_, v) => onUnattended?.call(v),
      ),
      if (unattendedLocked && lockedNote != null)
        Padding(
          padding: const EdgeInsets.only(left: 32, top: 4),
          child: NdLockedNote(lockedNote!),
        ),
      if (unattended && onChangePassword != null) ...[
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 32),
          child: Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (hasPermanentPassword)
                Text('••••••••••••', style: NdText.data.copyWith(color: c.ink, letterSpacing: 1.5)),
              NdButton(
                label: hasPermanentPassword ? s.changePassword : s.setPassword,
                variant: NdButtonVariant.secondary,
                size: NdButtonSize.small,
                onPressed: onChangePassword,
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 22),
      Text(s.whoCanConnect, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      _RadioRow(title: s.whoCompany, hint: s.whoCompanyHint, selected: false, enabled: false),
      const SizedBox(height: 8),
      _RadioRow(title: s.whoAnyone, hint: s.whoAnyoneHint, selected: true, enabled: true),
      const SizedBox(height: 22),
      Text(s.defaultPerms, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      NdPermissionList(
        items: [for (final p in shown) _plain(permItems[p.index])],
        values: [for (final p in shown) defaults[p] ?? true],
        onChanged: (i, v) => onDefaultChanged?.call(shown[i], v),
      ),
      const SizedBox(height: 6),
      Text(s.defaultPermsHint, style: NdText.caption.copyWith(color: c.muted)),
      if (lockedNote != null && shown.any(lockedPerms.contains)) ...[
        const SizedBox(height: 6),
        NdLockedNote('${lockedNote!}: ${[for (final p in shown) if (lockedPerms.contains(p)) permItems[p.index].title].join(', ')}'),
      ],
    ]);
  }

  NdPermission _plain(NdPermission p) => NdPermission(title: p.title, icon: p.icon);

  Widget _network(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    final statusText = switch (server) {
      NdServerState.online => s.serverStatusOk,
      NdServerState.connecting => s.serverConnecting,
      NdServerState.offline => s.serverOffline,
      NdServerState.serviceStopped => s.serviceStopped,
    };
    final ok = server == NdServerState.online;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(8)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.lock_outline, size: 20, color: c.brand),
          const SizedBox(width: 10),
          Expanded(
            child: Text(serversNote ?? s.serversLocked,
                style: NdText.body.copyWith(color: c.ink, fontSize: 14, height: 20 / 14)),
          ),
        ]),
      ),
      const SizedBox(height: 18),
      LayoutBuilder(builder: (context, box) {
        const gap = 14.0;
        final cols = box.maxWidth >= 240 * 2 + gap ? 2 : 1;
        final w = (box.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(spacing: gap, runSpacing: gap, children: [
          for (final f in servers) SizedBox(width: w, child: _ReadOnlyField(field: f)),
        ]);
      }),
      const SizedBox(height: 18),
      NdLabel(s.proxy),
      const SizedBox(height: 6),
      Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(proxy.isEmpty ? s.proxyNone : proxy,
            style: NdText.body.copyWith(color: c.ink, fontFamily: proxy.isEmpty ? null : NdFonts.mono)),
        if (proxyLocked && lockedNote != null) NdLockedNote(lockedNote!),
        if (onProxy != null)
          NdButton(
            label: s.configure,
            variant: NdButtonVariant.secondary,
            size: NdButtonSize.small,
            onPressed: onProxy,
          ),
      ]),
      const SizedBox(height: 18),
      Semantics(
        liveRegion: true,
        child: Row(children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: ok ? c.brand : c.danger, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Flexible(child: Text(statusText, style: NdText.body.copyWith(color: ok ? c.ink : c.danger, fontSize: 14))),
        ]),
      ),
    ]);
  }

  Widget _account(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    if (accountName == null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.notSignedIn, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(s.accountWhy, style: NdText.body.copyWith(color: c.muted)),
        if (onSignIn != null) ...[
          const SizedBox(height: 16),
          NdButton(label: s.signIn, onPressed: onSignIn),
        ],
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        ExcludeSemantics(
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.brandTint, shape: BoxShape.circle),
            child: Text(_initials(accountName!),
                style: NdText.heading.copyWith(color: c.brand, fontFamily: NdFonts.display)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(accountName!, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
            if (accountEmail != null && accountEmail!.isNotEmpty)
              Text(accountEmail!, style: NdText.body.copyWith(color: c.muted, fontSize: 14)),
          ]),
        ),
      ]),
      if (onSignOut != null) ...[
        const SizedBox(height: 18),
        NdButton(
          label: s.signOut,
          variant: NdButtonVariant.secondary,
          onPressed: onSignOut,
        ),
      ],
    ]);
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'[\s._@-]+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final a = parts.first.characters.first;
    final b = parts.length > 1 ? parts[1].characters.first : '';
    return (a + b).toUpperCase();
  }

  Widget _about(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Neo Desk $version',
          style: NdText.heading.copyWith(color: c.ink, fontSize: 20, height: 26 / 20, fontFamily: NdFonts.display)),
      const SizedBox(height: 2),
      Text(NdStrings.fill(s.buildFor, {'platform': platform}),
          style: NdText.body.copyWith(color: c.muted, fontSize: 14)),
      const SizedBox(height: 16),
      Text(s.aboutText, style: NdText.body.copyWith(color: c.ink)),
      const SizedBox(height: 16),
      Wrap(spacing: 8, runSpacing: 8, children: [
        if (onSource != null)
          NdButton(label: s.sourceCode, variant: NdButtonVariant.secondary, onPressed: onSource),
        if (onLicenses != null)
          NdButton(label: s.licenses, variant: NdButtonVariant.secondary, onPressed: onLicenses),
        if (onPrivacy != null)
          NdButton(label: s.privacy, variant: NdButtonVariant.secondary, onPressed: onPrivacy),
      ]),
    ]);
  }
}

class _TabList extends StatelessWidget {
  const _TabList({
    required this.tabs,
    required this.selected,
    required this.label,
    required this.onTab,
    required this.vertical,
  });

  final List<NdSettingsTab> tabs;
  final NdSettingsTab selected;
  final String Function(NdSettingsTab) label;
  final ValueChanged<NdSettingsTab> onTab;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final buttons = [
      for (final t in tabs)
        Semantics(
          selected: t == selected,
          child: NdPressable(
            onTap: () => onTab(t),
            semanticLabel: label(t),
            scale: false,
            builder: (context, states) {
              final on = t == selected;
              final hovered = states.contains(WidgetState.hovered);
              return ndWithFocusRing(
                focused: states.contains(WidgetState.focused),
                c: c,
                radius: 8,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  height: 40,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: on ? c.brandTint : (hovered ? c.select : Colors.transparent),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    label(t),
                    style: NdText.body.copyWith(
                      color: c.ink,
                      fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
    ];
    if (vertical) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final b in buttons) Padding(padding: const EdgeInsets.only(bottom: 2), child: b),
      ]);
    }
    return Wrap(spacing: 4, runSpacing: 4, children: buttons);
  }
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({
    required this.title,
    required this.hint,
    required this.selected,
    required this.enabled,
  });

  final String title;
  final String hint;
  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: selected ? c.brand : c.line, width: 2),
            ),
            alignment: Alignment.center,
            child: selected
                ? Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: NdText.body.copyWith(color: c.ink)),
              Text(hint, style: NdText.caption.copyWith(color: c.muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.field});
  final NdServerField field;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Semantics(
      label: field.label,
      value: field.value,
      readOnly: true,
      child: ExcludeSemantics(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          NdLabel(field.label),
          const SizedBox(height: 6),
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: c.line),
            ),
            child: Row(children: [
              Expanded(
                child: Text(field.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NdText.data.copyWith(color: c.muted)),
              ),
              Icon(Icons.lock_outline, size: 16, color: c.muted),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// A plain select: bordered box with the value, menu on click.
class _Select<T> extends StatelessWidget {
  const _Select({
    required this.value,
    required this.items,
    required this.onChanged,
    required this.semanticLabel,
  });

  final T value;
  final List<MapEntry<T, String>> items;
  final ValueChanged<T> onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final current = items.firstWhere((e) => e.key == value, orElse: () => items.first);
    return Container(
      height: 40,
      padding: const EdgeInsets.only(left: 12, right: 8),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.line),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: current.key,
          isExpanded: true,
          focusColor: Colors.transparent,
          dropdownColor: c.surfaceRaised,
          borderRadius: BorderRadius.circular(8),
          icon: Icon(Icons.expand_more, color: c.muted),
          style: NdText.body.copyWith(color: c.ink),
          items: [
            for (final e in items)
              DropdownMenuItem<T>(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
