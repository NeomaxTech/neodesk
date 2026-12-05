import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'pressable.dart';

class NdSegment<T> {
  const NdSegment(this.value, this.label, {this.icon});
  final T value;
  final String label;
  final IconData? icon;
}

/// Segmented switch: Control / View, history periods, theme.
class NdSegmented<T> extends StatelessWidget {
  const NdSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.height = 36,
  });

  final List<NdSegment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.lineSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final s in segments)
          Semantics(
            selected: s.value == value,
            inMutuallyExclusiveGroup: true,
            child: NdPressable(
              onTap: () => onChanged(s.value),
              semanticLabel: s.label,
              scale: false,
              builder: (context, states) {
                final selected = s.value == value;
                final hovered = states.contains(WidgetState.hovered);
                return ndWithFocusRing(
                  focused: states.contains(WidgetState.focused),
                  c: c,
                  radius: 6,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? c.surfaceRaised : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: selected ? Border.all(color: c.line) : null,
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (s.icon != null) ...[
                        Icon(s.icon, size: 16, color: selected || hovered ? c.ink : c.muted),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        s.label,
                        style: NdText.caption.copyWith(
                          color: selected || hovered ? c.ink : c.muted,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
      ]),
    );
  }
}

class NdNavItem {
  const NdNavItem({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

/// Left navigation of the technician's desktop screens.
class NdNavRail extends StatelessWidget {
  const NdNavRail({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
    this.header,
    this.footer,
    this.width = 240,
  });

  final List<NdNavItem> items;
  final int selected;
  final ValueChanged<int> onSelected;
  final Widget? header;
  final Widget? footer;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        border: Border(right: BorderSide(color: c.line)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (header != null) ...[header!, const SizedBox(height: 32)],
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: _NavTile(
              item: items[i],
              selected: i == selected,
              onTap: () => onSelected(i),
            ),
          ),
        const Spacer(),
        if (footer != null) footer!,
      ]),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.item, required this.selected, required this.onTap});
  final NdNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Semantics(
      selected: selected,
      child: NdPressable(
        onTap: onTap,
        semanticLabel: item.label,
        scale: false,
        builder: (context, states) {
          final hovered = states.contains(WidgetState.hovered);
          return ndWithFocusRing(
            focused: states.contains(WidgetState.focused),
            c: c,
            radius: 8,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? c.brandTint : (hovered ? c.select : Colors.transparent),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(children: [
                Icon(item.icon, size: 20, color: selected ? c.brand : c.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.label,
                    overflow: TextOverflow.ellipsis,
                    style: NdText.body.copyWith(
                      color: c.ink,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

/// Bottom of the nav rail: profile and server status.
class NdNavProfile extends StatelessWidget {
  const NdNavProfile({
    super.key,
    required this.name,
    required this.role,
    required this.serverLabel,
    this.serverOnline = true,
  });

  final String name;
  final String role;
  final String serverLabel;
  final bool serverOnline;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
        Text(role, style: NdText.caption.copyWith(color: c.muted)),
        const SizedBox(height: 8),
        Row(children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: serverOnline ? c.brand : c.danger,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(serverLabel,
                style: NdText.caption.copyWith(color: serverOnline ? c.muted : c.danger)),
          ),
        ]),
      ]),
    );
  }
}
