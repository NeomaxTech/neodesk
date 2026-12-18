import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'login_screen.dart' show NdField;

/// Where the listed devices come from.
enum NdAbSource { book, recent, favorites, lan, team }

String ndAbSourceLabel(NdAbSource s) {
  final m = NdL.m;
  return switch (s) {
    NdAbSource.book => m.abSourceBook,
    NdAbSource.recent => m.abSourceRecent,
    NdAbSource.favorites => m.abSourceFavorites,
    NdAbSource.lan => m.abSourceLan,
    NdAbSource.team => m.abSourceTeam,
  };
}

class NdAbDevice {
  const NdAbDevice({
    required this.id,
    required this.name,
    required this.status,
    this.client,
    this.system,
    this.favorite = false,
  });

  final String id;
  final String name;
  final NdStatus status;
  final String? client;
  final String? system;
  final bool favorite;
}

/// A group chip: a tag of the address book with its device count.
class NdAbGroup {
  const NdAbGroup(this.name, this.count);
  final String name;
  final int count;
}

/// The technician's devices: one table for the company address book,
/// recent sessions, favourites, the local network and team devices.
class NdAddressBookView extends StatelessWidget {
  const NdAddressBookView({
    super.key,
    required this.sources,
    required this.source,
    required this.onSource,
    required this.query,
    required this.devices,
    required this.onConnect,
    this.books = const [],
    this.book,
    this.onBook,
    this.groups = const [],
    this.allCount,
    this.group,
    this.onGroup,
    this.loading = false,
    this.error,
    this.onRetry,
    this.signedOut = false,
    this.onSignIn,
    this.readOnly = false,
    this.onAdd,
    this.onScan,
    this.onRefresh,
    this.onFiles,
    this.onFavorite,
    this.onRemove,
    this.showTitle = true,
  });

  final List<NdAbSource> sources;
  final NdAbSource source;
  final ValueChanged<NdAbSource> onSource;

  /// Address books the technician can open: key and visible name.
  final List<MapEntry<String, String>> books;
  final String? book;
  final ValueChanged<String>? onBook;

  /// Group chips; [group] null means all.
  final List<NdAbGroup> groups;

  /// Devices in the book before the group filter.
  final int? allCount;
  final String? group;
  final ValueChanged<String?>? onGroup;

  final TextEditingController query;
  final List<NdAbDevice> devices;
  final bool loading;
  final String? error;
  final VoidCallback? onRetry;
  final bool signedOut;
  final VoidCallback? onSignIn;
  final bool readOnly;
  final VoidCallback? onAdd;
  final VoidCallback? onScan;
  final VoidCallback? onRefresh;
  final ValueChanged<String> onConnect;
  final ValueChanged<String>? onFiles;
  final void Function(String id, bool favorite)? onFavorite;
  final ValueChanged<String>? onRemove;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 16,
          children: [
            if (showTitle)
              Semantics(
                header: true,
                child: Text(NdL.s.navAddressBook, style: NdText.title.copyWith(color: c.ink)),
              ),
            Wrap(spacing: 8, runSpacing: 8, children: [
              SizedBox(width: 240, child: _Search(controller: query)),
              if (onScan != null)
                NdButton(
                  label: m.abScan,
                  icon: Icons.radar,
                  variant: NdButtonVariant.secondary,
                  size: NdButtonSize.medium,
                  onPressed: loading ? null : onScan,
                ),
              if (onRefresh != null)
                NdIconButton(
                  icon: Icons.refresh,
                  semanticLabel: m.abRefresh,
                  size: 40,
                  onPressed: loading ? null : onRefresh,
                ),
              if (onAdd != null)
                NdButton(label: m.abAddDevice, icon: Icons.add, onPressed: onAdd),
            ]),
          ],
        ),
        const SizedBox(height: 20),
        Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          if (sources.length > 1)
            NdSegmented<NdAbSource>(
              segments: [for (final s in sources) NdSegment(s, ndAbSourceLabel(s))],
              value: source,
              onChanged: onSource,
            ),
          if (books.length > 1 && onBook != null)
            SizedBox(
              width: 240,
              child: _BookSelect(
                value: book ?? books.first.key,
                items: books,
                onChanged: onBook!,
              ),
            ),
        ]),
        if (groups.isNotEmpty && !signedOut) ...[
          const SizedBox(height: 16),
          Semantics(
            label: m.abGroups,
            container: true,
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              _Chip(
                label: m.abAll,
                count: allCount,
                selected: group == null,
                onTap: () => onGroup?.call(null),
              ),
              for (final g in groups)
                _Chip(
                  label: g.name,
                  count: g.count,
                  selected: group == g.name,
                  onTap: () => onGroup?.call(group == g.name ? null : g.name),
                ),
            ]),
          ),
        ],
        if (readOnly && !signedOut) ...[
          const SizedBox(height: 12),
          NdLockedNote(m.abReadOnly),
        ],
        if (error != null) ...[
          const SizedBox(height: 16),
          NdErrorBanner(
            text: NdStrings.fill(m.abLoadFailed, {'error': error!}),
            action: onRetry == null
                ? null
                : NdButton(
                    label: m.retry,
                    variant: NdButtonVariant.ghost,
                    size: NdButtonSize.small,
                    onPressed: onRetry,
                  ),
          ),
        ],
        const SizedBox(height: 20),
        Expanded(child: _table(context)),
      ]),
    );
  }

  String get _emptyText {
    final m = NdL.m;
    return switch (source) {
      NdAbSource.book => m.abEmptyBook,
      NdAbSource.recent => m.abEmptyRecent,
      NdAbSource.favorites => m.abEmptyFavorites,
      NdAbSource.lan => m.abEmptyLan,
      NdAbSource.team => m.abEmptyTeam,
    };
  }

  Widget _table(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    Widget frame(Widget child) => Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: c.surfaceRaised,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: c.line),
          ),
          child: child,
        );

    if (signedOut) {
      return Align(
        alignment: Alignment.topCenter,
        child: frame(SizedBox(
          width: double.infinity,
          child: NdEmptyState(
            icon: Icons.menu_book_outlined,
            text: m.abSignInHint,
            action: onSignIn == null ? null : NdButton(label: m.signIn, onPressed: onSignIn),
          ),
        )),
      );
    }

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: query,
      builder: (context, q, _) {
        final rows = ndFilterDevices(devices, q.text);
        return LayoutBuilder(builder: (context, box) {
          final width = box.maxWidth < 760 ? 760.0 : box.maxWidth;
          final body = loading && devices.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: c.brand,
                    backgroundColor: c.lineSoft,
                  ),
                )
              : rows.isEmpty
                  ? NdEmptyState(
                      icon: devices.isEmpty ? Icons.devices_other_outlined : Icons.search_off,
                      text: devices.isEmpty ? _emptyText : m.abNothingFound,
                      action: devices.isEmpty && source == NdAbSource.book && onAdd != null
                          ? NdButton(
                              label: m.abAddDevice,
                              variant: NdButtonVariant.secondary,
                              onPressed: onAdd,
                            )
                          : null,
                    )
                  : null;
          final table = SizedBox(
            width: width,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const _HeaderRow(),
              if (loading && devices.isNotEmpty)
                LinearProgressIndicator(minHeight: 2, color: c.brand, backgroundColor: c.lineSoft),
              if (body != null)
                body
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: rows.length,
                    itemBuilder: (context, i) => _DeviceRow(
                      device: rows[i],
                      last: i == rows.length - 1,
                      onConnect: onConnect,
                      onFiles: onFiles,
                      onFavorite: onFavorite,
                      onRemove: onRemove,
                    ),
                  ),
                ),
            ]),
          );
          return Align(
            alignment: Alignment.topCenter,
            child: frame(
              box.maxWidth < 760
                  ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: table)
                  : table,
            ),
          );
        });
      },
    );
  }
}

/// Search by name, client or ID; spaces in the ID are ignored.
List<NdAbDevice> ndFilterDevices(List<NdAbDevice> devices, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return devices;
  final digits = q.replaceAll(' ', '');
  return devices.where((d) {
    if (d.name.toLowerCase().contains(q)) return true;
    if ((d.client ?? '').toLowerCase().contains(q)) return true;
    return digits.isNotEmpty && d.id.replaceAll(' ', '').toLowerCase().contains(digits);
  }).toList();
}

const _colId = 118.0;
const _colStatus = 108.0;
const _colAction = 192.0;

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    Widget h(String t) => Text(t, style: NdText.label.copyWith(color: c.muted));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
      child: Row(children: [
        Expanded(flex: 3, child: h(m.abColDevice)),
        SizedBox(width: _colId, child: h('ID')),
        Expanded(flex: 3, child: h(m.abColClient)),
        Expanded(flex: 2, child: h(m.abColSystem)),
        SizedBox(width: _colStatus, child: h(m.abColStatus)),
        SizedBox(
          width: _colAction,
          child: Semantics(label: m.abColAction, child: const SizedBox.shrink()),
        ),
      ]),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.device,
    required this.last,
    required this.onConnect,
    this.onFiles,
    this.onFavorite,
    this.onRemove,
  });

  final NdAbDevice device;
  final bool last;
  final ValueChanged<String> onConnect;
  final ValueChanged<String>? onFiles;
  final void Function(String id, bool favorite)? onFavorite;
  final ValueChanged<String>? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    final m = NdL.m;
    final d = device;
    final offline = d.status == NdStatus.offline;
    final statusLabel = switch (d.status) {
      NdStatus.online => s.online,
      NdStatus.offline => s.offline,
      NdStatus.session => s.inSession,
    };
    final dot = switch (d.status) {
      NdStatus.online => c.brand,
      NdStatus.offline => c.muted,
      NdStatus.session => c.signal,
    };
    final hasMenu = onFiles != null || onFavorite != null || onRemove != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(children: [
        Expanded(
          flex: 3,
          child: Row(children: [
            if (d.favorite) ...[
              Icon(Icons.star_rounded, size: 16, color: c.signal, semanticLabel: m.abSourceFavorites),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                d.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600),
              ),
            ),
          ]),
        ),
        SizedBox(
          width: _colId,
          child: Text(ndFormatId(d.id), style: NdText.data.copyWith(color: c.ink)),
        ),
        Expanded(
          flex: 3,
          child: Text(
            (d.client ?? '').isEmpty ? m.abUnknown : d.client!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NdText.body.copyWith(color: c.muted),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            (d.system ?? '').isEmpty ? m.abUnknown : d.system!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NdText.body.copyWith(color: c.muted),
          ),
        ),
        SizedBox(
          width: _colStatus,
          child: Row(children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(statusLabel, style: NdText.caption.copyWith(color: c.ink)),
            ),
          ]),
        ),
        SizedBox(
          width: _colAction,
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            NdButton(
              label: s.connect,
              size: NdButtonSize.small,
              variant: offline ? NdButtonVariant.secondary : NdButtonVariant.primary,
              semanticLabel: '${s.connect}: ${d.name}',
              onPressed: () => onConnect(d.id),
            ),
            if (hasMenu) ...[
              const SizedBox(width: 4),
              _RowMenu(
                device: d,
                onFiles: onFiles,
                onFavorite: onFavorite,
                onRemove: onRemove,
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}

enum _RowAction { files, favorite, unfavorite, remove }

class _RowMenu extends StatelessWidget {
  const _RowMenu({required this.device, this.onFiles, this.onFavorite, this.onRemove});

  final NdAbDevice device;
  final ValueChanged<String>? onFiles;
  final void Function(String id, bool favorite)? onFavorite;
  final ValueChanged<String>? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final s = NdL.s;
    final m = NdL.m;
    PopupMenuItem<_RowAction> item(_RowAction a, IconData icon, String label, {bool danger = false}) =>
        PopupMenuItem<_RowAction>(
          value: a,
          height: 40,
          child: Row(children: [
            Icon(icon, size: 18, color: danger ? c.danger : c.muted),
            const SizedBox(width: 10),
            Text(label, style: NdText.body.copyWith(color: danger ? c.danger : c.ink)),
          ]),
        );
    return PopupMenuButton<_RowAction>(
      tooltip: NdStrings.fill(m.abMore, {'name': device.name}),
      icon: Icon(Icons.more_horiz, color: c.muted),
      iconSize: 20,
      splashRadius: 18,
      position: PopupMenuPosition.under,
      onSelected: (a) {
        switch (a) {
          case _RowAction.files:
            onFiles?.call(device.id);
          case _RowAction.favorite:
            onFavorite?.call(device.id, true);
          case _RowAction.unfavorite:
            onFavorite?.call(device.id, false);
          case _RowAction.remove:
            onRemove?.call(device.id);
        }
      },
      itemBuilder: (context) => [
        if (onFiles != null) item(_RowAction.files, Icons.folder_open_outlined, s.transferFiles),
        if (onFavorite != null)
          device.favorite
              ? item(_RowAction.unfavorite, Icons.star_rounded, m.abRemoveFavorite)
              : item(_RowAction.favorite, Icons.star_outline_rounded, m.abAddFavorite),
        if (onRemove != null) item(_RowAction.remove, Icons.delete_outline, m.abRemove, danger: true),
      ],
    );
  }
}

class _Search extends StatelessWidget {
  const _Search({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    OutlineInputBorder border(Color color, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: color, width: w),
        );
    return Semantics(
      label: m.abSearchLabel,
      textField: true,
      child: SizedBox(
        height: 40,
        child: TextField(
          controller: controller,
          style: NdText.body.copyWith(color: c.ink),
          cursorColor: c.brand,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: c.surfaceRaised,
            hintText: m.abSearch,
            hintStyle: NdText.body.copyWith(color: c.muted),
            prefixIcon: Icon(Icons.search, size: 18, color: c.muted),
            prefixIconConstraints: const BoxConstraints(minWidth: 36),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, v, _) => v.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      icon: Icon(Icons.close, size: 16, color: c.muted),
                      tooltip: NdL.s.close,
                      splashRadius: 16,
                      onPressed: controller.clear,
                    ),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: border(c.line),
            enabledBorder: border(c.line),
            focusedBorder: border(c.brand, 1.5),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap, this.count});
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return NdPressable(
      onTap: onTap,
      semanticLabel: count == null ? label : '$label, $count',
      builder: (context, states) {
        final hovered = states.contains(WidgetState.hovered);
        return ndWithFocusRing(
          focused: states.contains(WidgetState.focused),
          c: c,
          radius: 999,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: selected ? c.brandTint : (hovered ? c.select : c.surfaceRaised),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: selected ? c.brand : c.line),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(
                label,
                style: NdText.caption.copyWith(
                  fontSize: 14,
                  color: c.ink,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 8),
                Text('$count', style: NdText.data.copyWith(fontSize: 12, color: c.muted)),
              ],
            ]),
          ),
        );
      },
    );
  }
}

class _BookSelect extends StatelessWidget {
  const _BookSelect({required this.value, required this.items, required this.onChanged});
  final String value;
  final List<MapEntry<String, String>> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final current = items.any((e) => e.key == value) ? value : items.first.key;
    return Semantics(
      label: NdL.m.abBook,
      child: Container(
        height: 36,
        padding: const EdgeInsets.only(left: 12, right: 8),
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.line),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: current,
            isExpanded: true,
            focusColor: Colors.transparent,
            dropdownColor: c.surfaceRaised,
            borderRadius: BorderRadius.circular(8),
            icon: Icon(Icons.expand_more, color: c.muted),
            style: NdText.body.copyWith(color: c.ink),
            items: [
              for (final e in items)
                DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      ),
    );
  }
}

/// "New device": ID and name. [error] comes back from the server.
class NdAddDeviceView extends StatelessWidget {
  const NdAddDeviceView({
    super.key,
    required this.id,
    required this.name,
    required this.onAdd,
    required this.onCancel,
    this.idError,
    this.error,
    this.busy = false,
    this.bookName,
  });

  final TextEditingController id;
  final TextEditingController name;
  final VoidCallback? onAdd;
  final VoidCallback onCancel;
  final String? idError;
  final String? error;
  final bool busy;

  /// Shown under the title when the technician has more than one book.
  final String? bookName;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    return Container(
      width: 440,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(header: true, child: Text(m.abNewDevice, style: NdText.heading.copyWith(color: c.ink))),
        if (bookName != null) ...[
          const SizedBox(height: 2),
          Text(bookName!, style: NdText.caption.copyWith(color: c.muted)),
        ],
        const SizedBox(height: 16),
        NdField(
          label: m.abComputerId,
          controller: id,
          error: idError,
          enabled: !busy,
          autofocus: true,
          mono: true,
          hint: '0 000 000 000',
          keyboardType: TextInputType.text,
          onSubmitted: (_) => onAdd?.call(),
        ),
        const SizedBox(height: 6),
        Text(m.abNewDeviceHint, style: NdText.caption.copyWith(color: c.muted)),
        const SizedBox(height: 16),
        NdField(
          label: m.abName,
          controller: name,
          hint: m.abNamePlaceholder,
          enabled: !busy,
          onSubmitted: (_) => onAdd?.call(),
        ),
        if (error != null) ...[
          const SizedBox(height: 16),
          NdErrorBanner(text: error!),
        ],
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          NdButton(label: m.cancel, variant: NdButtonVariant.secondary, onPressed: busy ? null : onCancel),
          const SizedBox(width: 8),
          NdButton(label: m.abAdd, onPressed: busy ? null : onAdd),
        ]),
      ]),
    );
  }
}

/// A short yes/no question in NeoDesk style.
class NdConfirmView extends StatelessWidget {
  const NdConfirmView({
    super.key,
    required this.title,
    required this.action,
    required this.onConfirm,
    required this.onCancel,
    this.text,
    this.danger = false,
  });

  final String title;
  final String? text;
  final String action;
  final bool danger;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      width: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(header: true, child: Text(title, style: NdText.heading.copyWith(color: c.ink))),
        if (text != null) ...[
          const SizedBox(height: 8),
          Text(text!, style: NdText.body.copyWith(color: c.muted)),
        ],
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          NdButton(label: NdL.m.cancel, variant: NdButtonVariant.secondary, onPressed: onCancel),
          const SizedBox(width: 8),
          NdButton(
            label: action,
            variant: danger ? NdButtonVariant.danger : NdButtonVariant.primary,
            onPressed: onConfirm,
          ),
        ]),
      ]),
    );
  }
}
