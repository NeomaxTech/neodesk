import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'address_book_screen.dart' show NdAbDevice, ndFilterDevices;
import 'mobile_shell.dart';

enum NdMobileAbFilter { all, favorites, online, offline }

List<NdAbDevice> ndMobileAbFilter(List<NdAbDevice> all, NdMobileAbFilter f) => switch (f) {
      NdMobileAbFilter.all => all,
      NdMobileAbFilter.favorites => all.where((d) => d.favorite).toList(),
      NdMobileAbFilter.online => all.where((d) => d.status != NdStatus.offline).toList(),
      NdMobileAbFilter.offline => all.where((d) => d.status == NdStatus.offline).toList(),
    };

/// The company address book on the phone: search, status chips, devices
/// grouped by client; a row opens to show details and Connect.
class NdMobileAddressBookView extends StatelessWidget {
  const NdMobileAddressBookView({
    super.key,
    required this.devices,
    required this.query,
    required this.filter,
    required this.onFilter,
    required this.onBack,
    required this.onConnect,
    required this.onFavorite,
    this.expanded,
    this.onExpand,
    this.org,
    this.onAdd,
    this.notice,
    this.loading = false,
    this.error,
    this.onRetry,
    this.signedOut = false,
    this.onSignIn,
  });

  final List<NdAbDevice> devices;
  final TextEditingController query;
  final NdMobileAbFilter filter;
  final ValueChanged<NdMobileAbFilter> onFilter;
  final VoidCallback onBack;
  final ValueChanged<String> onConnect;
  final void Function(String id, bool favorite) onFavorite;
  final String? expanded;
  final ValueChanged<String?>? onExpand;
  final String? org;
  final VoidCallback? onAdd;

  /// A status line on top of the list, e.g. "device added".
  final String? notice;
  final bool loading;
  final String? error;
  final VoidCallback? onRetry;
  final bool signedOut;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final hasOrg = org != null && org!.isNotEmpty;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      NdMobileBackBar(
        label: mo.navConnect,
        onBack: onBack,
        action: onAdd == null || signedOut
            ? null
            : NdButton(
                label: mo.abAddDevice,
                icon: Icons.add,
                variant: NdButtonVariant.ghost,
                size: NdButtonSize.small,
                onPressed: onAdd,
              ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(
            header: true,
            child: Text(mo.addressBook,
                style: NdText.title.copyWith(fontSize: 24, height: 30 / 24, color: c.ink)),
          ),
          if (!signedOut)
            Text(hasOrg ? NdStrings.fill(mo.abSharedOrg, {'org': org!}) : mo.abShared,
                style: NdText.caption.copyWith(color: c.muted)),
        ]),
      ),
      if (signedOut)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.topCenter,
              child: NdMobileCard(
                child: SizedBox(
                  width: double.infinity,
                  child: NdEmptyState(
                    icon: Icons.menu_book_outlined,
                    text: NdL.m.abSignInHint,
                    action: onSignIn == null ? null : NdButton(label: NdL.m.signIn, onPressed: onSignIn),
                  ),
                ),
              ),
            ),
          ),
        )
      else ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: _Search(controller: query),
        ),
        const SizedBox(height: 10),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: query,
          builder: (context, q, _) {
            final found = ndFilterDevices(devices, q.text);
            int n(NdMobileAbFilter f) => ndMobileAbFilter(found, f).length;
            return Semantics(
              label: mo.abStatus,
              container: true,
              child: SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final (f, label) in [
                      (NdMobileAbFilter.all, mo.abAll),
                      (NdMobileAbFilter.favorites, mo.favorites),
                      (NdMobileAbFilter.online, mo.abOnline),
                      (NdMobileAbFilter.offline, mo.abOffline),
                    ]) ...[
                      NdPillChip(label: label, count: n(f), selected: filter == f, onTap: () => onFilter(f)),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Expanded(
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: query,
            builder: (context, q, _) => _list(context, q.text),
          ),
        ),
      ],
    ]);
  }

  Widget _list(BuildContext context, String q) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final rows = ndMobileAbFilter(ndFilterDevices(devices, q), filter);
    final groups = <String, List<NdAbDevice>>{};
    for (final d in rows) {
      final key = (d.client == null || d.client!.isEmpty) ? mo.abNoClient : d.client!;
      groups.putIfAbsent(key, () => []).add(d);
    }
    final hasOrg = org != null && org!.isNotEmpty;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 6, 16, 24), children: [
      if (loading) ...[
        LinearProgressIndicator(minHeight: 2, color: c.brand, backgroundColor: c.lineSoft),
        const SizedBox(height: 8),
      ],
      if (error != null) ...[
        NdErrorBanner(
          text: NdStrings.fill(NdL.m.abLoadFailed, {'error': error!}),
          action: onRetry == null
              ? null
              : NdButton(
                  label: NdL.m.retry,
                  variant: NdButtonVariant.ghost,
                  size: NdButtonSize.small,
                  onPressed: onRetry,
                ),
        ),
        const SizedBox(height: 10),
      ],
      if (notice != null) ...[
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(10)),
            child: Text(notice!, style: NdText.body.copyWith(fontSize: 14, height: 20 / 14, color: c.ink)),
          ),
        ),
        const SizedBox(height: 10),
      ],
      for (final e in groups.entries) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
          child: Semantics(
            header: true,
            child: Row(children: [
              Flexible(
                child: Text(e.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NdText.label.copyWith(color: c.muted)),
              ),
              const SizedBox(width: 6),
              Text('${e.value.length}', style: NdText.label.copyWith(color: c.muted, fontWeight: FontWeight.w400)),
            ]),
          ),
        ),
        NdMobileCard(
          child: Column(children: [
            for (var i = 0; i < e.value.length; i++)
              _AbRow(
                device: e.value[i],
                last: i == e.value.length - 1,
                expanded: expanded == e.value[i].id,
                onToggle: onExpand == null
                    ? null
                    : () => onExpand!(expanded == e.value[i].id ? null : e.value[i].id),
                onConnect: () => onConnect(e.value[i].id),
                onFavorite: () => onFavorite(e.value[i].id, !e.value[i].favorite),
              ),
          ]),
        ),
        const SizedBox(height: 6),
      ],
      if (rows.isEmpty && !loading)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.line),
          ),
          child: Column(children: [
            if (devices.isNotEmpty) ...[
              Text(mo.abNothingTitle, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
            ],
            Text(devices.isEmpty ? mo.abEmpty : mo.abNothingText,
                textAlign: TextAlign.center,
                style: NdText.body.copyWith(fontSize: 14, height: 20 / 14, color: c.muted)),
          ]),
        ),
      const SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(hasOrg ? NdStrings.fill(mo.abFooterOrg, {'org': org!}) : mo.abFooter,
            style: NdText.caption.copyWith(color: c.muted)),
      ),
    ]);
  }
}

class _AbRow extends StatelessWidget {
  const _AbRow({
    required this.device,
    required this.last,
    required this.expanded,
    required this.onConnect,
    required this.onFavorite,
    this.onToggle,
  });

  final NdAbDevice device;
  final bool last;
  final bool expanded;
  final VoidCallback? onToggle;
  final VoidCallback onConnect;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final d = device;
    final off = d.status == NdStatus.offline;
    final state = switch (d.status) {
      NdStatus.online => mo.online,
      NdStatus.offline => mo.offline,
      NdStatus.session => NdL.s.inSession.toLowerCase(),
    };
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
                    NdStatusDot(d.status),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Flexible(
                            child: Text(d.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                          ),
                          if (d.favorite) ...[
                            const SizedBox(width: 6),
                            Icon(Icons.star_rounded, size: 16, color: c.brand),
                          ],
                        ]),
                        Text.rich(
                          TextSpan(children: [
                            TextSpan(text: ndFormatId(d.id), style: NdText.data),
                            TextSpan(text: ' · $state'),
                          ]),
                          style: NdText.caption.copyWith(color: c.muted),
                        ),
                      ]),
                    ),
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
                  padding: const EdgeInsets.fromLTRB(36, 0, 14, 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (d.system != null && d.system!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(children: [
                          SizedBox(
                            width: 96,
                            child: Text(mo.abSystem, style: NdText.caption.copyWith(color: c.muted)),
                          ),
                          Expanded(
                            child: Text(d.system!, style: NdText.caption.copyWith(color: c.ink)),
                          ),
                        ]),
                      ),
                    Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      if (off)
                        Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.lineSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(mo.abSwitchedOff,
                              style: NdText.body.copyWith(fontSize: 14, color: c.muted, fontWeight: FontWeight.w600)),
                        )
                      else
                        NdButton(label: mo.connect, onPressed: onConnect),
                      NdButton(
                        label: d.favorite ? mo.favRemove : mo.favAdd,
                        variant: NdButtonVariant.secondary,
                        onPressed: onFavorite,
                      ),
                    ]),
                  ]),
                ),
        ),
      ]),
    );
  }
}

class _Search extends StatelessWidget {
  const _Search({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    OutlineInputBorder border(Color color, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: w),
        );
    return Semantics(
      label: mo.abSearchLabel,
      textField: true,
      child: TextField(
        controller: controller,
        style: NdText.body.copyWith(color: c.ink),
        cursorColor: c.brand,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: c.surfaceRaised,
          hintText: mo.abSearch,
          hintStyle: NdText.body.copyWith(color: c.muted),
          prefixIcon: Icon(Icons.search, size: 20, color: c.muted),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, v, _) => v.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    icon: Icon(Icons.close, size: 18, color: c.muted),
                    tooltip: NdL.s.close,
                    onPressed: controller.clear,
                  ),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          border: border(c.line),
          enabledBorder: border(c.line),
          focusedBorder: border(c.brand, 2),
        ),
      ),
    );
  }
}

/// The "New device" sheet: computer ID, name and client.
class NdMobileAddDeviceSheet extends StatelessWidget {
  const NdMobileAddDeviceSheet({
    super.key,
    required this.id,
    required this.name,
    required this.onAdd,
    required this.onCancel,
    this.clients = const [],
    this.client,
    this.onClient,
    this.busy = false,
    this.error,
  });

  final TextEditingController id;
  final TextEditingController name;
  final VoidCallback onAdd;
  final VoidCallback onCancel;
  final List<String> clients;
  final String? client;
  final ValueChanged<String?>? onClient;
  final bool busy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    OutlineInputBorder border(Color color, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: color, width: w),
        );
    InputDecoration deco(String hint, {bool mono = false}) => InputDecoration(
          isDense: true,
          filled: true,
          fillColor: c.surface,
          hintText: hint,
          hintStyle: (mono ? NdText.data.copyWith(fontSize: 16) : NdText.body).copyWith(color: c.muted),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          border: border(c.line),
          enabledBorder: border(c.line),
          focusedBorder: border(c.brand, 2),
        );
    Widget label(String t) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(t, style: NdText.label.copyWith(color: c.ink)),
        );
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: Listenable.merge([id, name]),
          builder: (context, _) {
            final raw = ndRawId(id.text.trim());
            final ready = raw.length >= 9 && name.text.trim().isNotEmpty && !busy;
            return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                header: true,
                child: Text(mo.abNewDevice, style: NdText.heading.copyWith(fontSize: 20, color: c.ink)),
              ),
              const SizedBox(height: 2),
              Text(mo.abNewHint, style: NdText.caption.copyWith(color: c.muted)),
              const SizedBox(height: 16),
              label(mo.abIdField),
              TextField(
                controller: id,
                autofocus: true,
                enabled: !busy,
                inputFormatters: [ndIdInputFormatter()],
                keyboardType: TextInputType.number,
                style: NdText.data.copyWith(fontSize: 16, color: c.ink),
                decoration: deco('0 000 000 000', mono: true),
              ),
              const SizedBox(height: 14),
              label(mo.abNameField),
              TextField(
                controller: name,
                enabled: !busy,
                textCapitalization: TextCapitalization.sentences,
                style: NdText.body.copyWith(color: c.ink),
                decoration: deco(mo.abNamePlaceholder),
              ),
              if (clients.isNotEmpty && onClient != null) ...[
                const SizedBox(height: 14),
                label(mo.abClientField),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final cl in clients)
                    NdPillChip(
                      label: cl,
                      selected: client == cl,
                      onTap: () => onClient!(client == cl ? null : cl),
                    ),
                ]),
              ],
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error!, style: NdText.caption.copyWith(color: c.danger)),
              ],
              const SizedBox(height: 20),
              Row(children: [
                Expanded(
                  child: NdButton(
                    label: NdL.m.cancel,
                    variant: NdButtonVariant.secondary,
                    size: NdButtonSize.large,
                    expand: true,
                    onPressed: busy ? null : onCancel,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: NdButton(
                    label: mo.abAdd,
                    size: NdButtonSize.large,
                    expand: true,
                    onPressed: ready ? onAdd : null,
                  ),
                ),
              ]),
            ]);
          },
        ),
      ),
    );
  }
}
