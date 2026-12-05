import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'basics.dart';
import 'id.dart';
import 'pressable.dart';

/// Device in the address book, recents and favourites.
class NdDeviceRow extends StatelessWidget {
  const NdDeviceRow({
    super.key,
    required this.name,
    required this.id,
    required this.status,
    required this.statusLabel,
    this.client,
    this.os,
    this.osIcon,
    this.action,
    this.onTap,
    this.selected = false,
  });

  final String name;
  final String id;
  final NdStatus status;
  final String statusLabel;
  final String? client;
  final String? os;
  final IconData? osIcon;
  final Widget? action;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final meta = [if (client != null) client!, if (os != null) os!].join(' · ');
    return NdPressable(
      onTap: onTap,
      semanticLabel: '$name, ${ndFormatId(id)}, $statusLabel',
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
              color: selected ? c.brandTint : (hovered ? c.select : c.surfaceRaised),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: selected ? c.brandTint : c.line),
            ),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.lineSoft,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(osIcon ?? Icons.desktop_windows_outlined, size: 20, color: c.muted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(ndFormatId(id), style: NdText.data.copyWith(color: c.muted)),
                      if (meta.isNotEmpty)
                        Text(meta, style: NdText.caption.copyWith(color: c.muted)),
                    ],
                  ),
                ]),
              ),
              const SizedBox(width: 12),
              NdStatusBadge(status: status, label: statusLabel),
              if (action != null) ...[const SizedBox(width: 12), action!],
            ]),
          ),
        );
      },
    );
  }
}
