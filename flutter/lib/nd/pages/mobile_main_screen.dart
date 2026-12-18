import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'address_book_screen.dart' show NdAbDevice;
import 'mobile_shell.dart';

enum NdMobileDevicesTab { recent, favorites }

/// The technician's home on the phone: ID field, recent and favourite
/// devices (favourites can be reordered), links to the address book and the
/// history.
class NdMobileMainView extends StatelessWidget {
  const NdMobileMainView({
    super.key,
    required this.idController,
    required this.onConnect,
    required this.tab,
    required this.onTab,
    required this.recent,
    required this.favorites,
    required this.onOpen,
    required this.onFavorite,
    this.editing = false,
    this.onEdit,
    this.onMove,
    this.onAddressBook,
    this.onHistory,
    this.org,
  });

  final TextEditingController idController;
  final ValueChanged<String> onConnect;
  final NdMobileDevicesTab tab;
  final ValueChanged<NdMobileDevicesTab> onTab;
  final List<NdAbDevice> recent;

  /// In the technician's order.
  final List<NdAbDevice> favorites;
  final ValueChanged<String> onOpen;
  final void Function(String id, bool favorite) onFavorite;
  final bool editing;
  final VoidCallback? onEdit;

  /// Moves a favourite one place: -1 up, 1 down.
  final void Function(String id, int delta)? onMove;
  final VoidCallback? onAddressBook;
  final VoidCallback? onHistory;
  final String? org;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final list = tab == NdMobileDevicesTab.favorites ? favorites : recent;
    final reorder = tab == NdMobileDevicesTab.favorites && editing;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      NdMobileTopBar(org: org),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), children: [
          _ConnectCard(controller: idController, onConnect: onConnect),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(mo.devices, style: NdText.heading.copyWith(color: c.ink)),
              ),
            ),
            Semantics(
              label: mo.whichDevices,
              container: true,
              child: NdSegmented<NdMobileDevicesTab>(
                segments: [
                  NdSegment(NdMobileDevicesTab.recent, mo.recent),
                  NdSegment(NdMobileDevicesTab.favorites, mo.favorites),
                ],
                value: tab,
                onChanged: onTab,
              ),
            ),
          ]),
          if (tab == NdMobileDevicesTab.favorites && favorites.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(children: [
              Expanded(
                child: Text(NdStrings.fill(mo.favCount, {'n': '${favorites.length}'}),
                    style: NdText.caption.copyWith(color: c.muted)),
              ),
              if (favorites.length > 1 && onEdit != null)
                NdButton(
                  label: editing ? mo.done : mo.reorder,
                  variant: NdButtonVariant.ghost,
                  size: NdButtonSize.small,
                  onPressed: onEdit,
                ),
            ]),
          ],
          const SizedBox(height: 10),
          if (list.isEmpty)
            _EmptyBox(
              title: tab == NdMobileDevicesTab.favorites ? mo.favEmptyTitle : null,
              text: tab == NdMobileDevicesTab.favorites ? mo.favEmptyText : mo.recentEmpty,
            )
          else
            NdMobileCard(
              child: Column(children: [
                for (var i = 0; i < list.length; i++)
                  _DeviceRow(
                    device: list[i],
                    last: i == list.length - 1,
                    reorder: reorder,
                    first: i == 0,
                    lastInList: i == list.length - 1,
                    onOpen: () => onOpen(list[i].id),
                    onFavorite: () => onFavorite(list[i].id, !list[i].favorite),
                    onUp: onMove == null ? null : () => onMove!(list[i].id, -1),
                    onDown: onMove == null ? null : () => onMove!(list[i].id, 1),
                  ),
              ]),
            ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 4, children: [
            if (onAddressBook != null)
              NdButton(
                label: mo.addressBook,
                icon: Icons.menu_book_outlined,
                variant: NdButtonVariant.ghost,
                onPressed: onAddressBook,
              ),
            if (onHistory != null)
              NdButton(
                label: mo.history,
                icon: Icons.history,
                variant: NdButtonVariant.ghost,
                onPressed: onHistory,
              ),
          ]),
        ]),
      ),
    ]);
  }
}

class _ConnectCard extends StatelessWidget {
  const _ConnectCard({required this.controller, required this.onConnect});
  final TextEditingController controller;
  final ValueChanged<String> onConnect;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    return NdMobileCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, v, _) {
          final raw = ndRawId(v.text.trim());
          final ready = raw.length >= 9 || (raw.isNotEmpty && !RegExp(r'^\d+$').hasMatch(raw));
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(mo.idLabel, style: NdText.label.copyWith(color: c.muted)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              inputFormatters: [ndIdInputFormatter()],
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.go,
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: ready ? (_) => onConnect(raw) : null,
              cursorColor: c.brand,
              style: NdText.deviceId.copyWith(fontSize: 24, height: 1.2, color: c.ink),
              decoration: InputDecoration(
                filled: true,
                fillColor: c.surface,
                hintText: '0 000 000 000',
                hintStyle: NdText.deviceId.copyWith(fontSize: 24, height: 1.2, color: c.line),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: c.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: c.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: c.brand, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(ready ? mo.idHintReady : mo.idHint, style: NdText.caption.copyWith(color: c.muted)),
            const SizedBox(height: 12),
            NdButton(
              label: mo.connect,
              size: NdButtonSize.large,
              expand: true,
              onPressed: ready ? () => onConnect(raw) : null,
            ),
          ]);
        },
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.device,
    required this.last,
    required this.reorder,
    required this.first,
    required this.lastInList,
    required this.onOpen,
    required this.onFavorite,
    this.onUp,
    this.onDown,
  });

  final NdAbDevice device;
  final bool last;
  final bool reorder;
  final bool first;
  final bool lastInList;
  final VoidCallback onOpen;
  final VoidCallback onFavorite;
  final VoidCallback? onUp;
  final VoidCallback? onDown;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final d = device;
    Widget arrow(IconData icon, String label, VoidCallback? onTap) => Semantics(
          button: true,
          label: label,
          enabled: onTap != null,
          child: SizedBox(
            width: 40,
            height: 48,
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(icon, size: 22),
              color: c.ink,
              disabledColor: c.line,
              onPressed: onTap,
            ),
          ),
        );
    return Container(
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.lineSoft)),
      ),
      child: Row(children: [
        Expanded(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: reorder ? null : onOpen,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
                  child: Row(children: [
                    NdStatusDot(d.status),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(d.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                        Text.rich(
                          TextSpan(children: [
                            TextSpan(text: ndFormatId(d.id), style: NdText.data),
                            TextSpan(text: ' · ${d.status == NdStatus.offline ? mo.offline : mo.online}'),
                          ]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NdText.caption.copyWith(color: c.muted),
                        ),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
        if (reorder) ...[
          arrow(Icons.keyboard_arrow_up, NdStrings.fill(mo.up, {'name': d.name}), first ? null : onUp),
          arrow(Icons.keyboard_arrow_down, NdStrings.fill(mo.down, {'name': d.name}), lastInList ? null : onDown),
        ],
        Semantics(
          button: true,
          toggled: d.favorite,
          label: NdStrings.fill(d.favorite ? mo.favRemoveNamed : mo.favAddNamed, {'name': d.name}),
          child: SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(d.favorite ? Icons.star_rounded : Icons.star_outline_rounded, size: 24),
              color: d.favorite ? c.brand : c.muted,
              onPressed: onFavorite,
            ),
          ),
        ),
        const SizedBox(width: 4),
      ]),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox({this.title, required this.text});
  final String? title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line),
      ),
      child: Column(children: [
        if (title != null) ...[
          Text(title!, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
        ],
        Text(text,
            textAlign: TextAlign.center,
            style: NdText.body.copyWith(fontSize: 14, height: 20 / 14, color: c.muted)),
      ]),
    );
  }
}
