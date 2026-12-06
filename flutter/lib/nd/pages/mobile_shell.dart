import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';

/// A bottom navigation item of the phone app.
class NdBottomItem {
  const NdBottomItem({required this.icon, required this.label, this.badge = false});
  final IconData icon;
  final String label;

  /// A dot on the icon: something is waiting there.
  final bool badge;
}

/// The phone app's bottom navigation: Connect, My screen, Settings.
class NdBottomNav extends StatelessWidget {
  const NdBottomNav({super.key, required this.items, required this.selected, required this.onSelected});

  final List<NdBottomItem> items;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == selected,
                  child: NdPressable(
                    onTap: () => onSelected(i),
                    builder: (context, _) => SizedBox(
                      height: 52,
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Stack(clipBehavior: Clip.none, children: [
                          Icon(items[i].icon, size: 22, color: i == selected ? c.brand : c.muted),
                          if (items[i].badge)
                            Positioned(
                              right: -3,
                              top: -2,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(color: c.signal, shape: BoxShape.circle),
                              ),
                            ),
                        ]),
                        const SizedBox(height: 2),
                        Text(
                          items[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NdText.label.copyWith(
                            color: i == selected ? c.brand : c.muted,
                            fontWeight: i == selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Logo, product name and the company on the right.
class NdMobileTopBar extends StatelessWidget {
  const NdMobileTopBar({super.key, this.org});
  final String? org;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(children: [
        const NdLogo(size: 28),
        const SizedBox(width: 10),
        Text('Neo Desk', style: NdText.heading.copyWith(fontSize: 20, height: 26 / 20, color: c.ink)),
        const SizedBox(width: 12),
        Expanded(
          child: org == null || org!.isEmpty
              ? const SizedBox.shrink()
              : Text(org!,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NdText.caption.copyWith(color: c.muted)),
        ),
      ]),
    );
  }
}

/// "‹ Connect" back link with an optional action on the right.
class NdMobileBackBar extends StatelessWidget {
  const NdMobileBackBar({super.key, required this.label, required this.onBack, this.action});
  final String label;
  final VoidCallback onBack;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 8, 0),
      child: Row(children: [
        Semantics(
          button: true,
          label: NdL.mo.back,
          child: NdPressable(
            onTap: onBack,
            builder: (context, _) => SizedBox(
              height: 44,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.chevron_left, size: 22, color: c.brand),
                  const SizedBox(width: 2),
                  Text(label, style: NdText.body.copyWith(color: c.brand, fontWeight: FontWeight.w500)),
                ]),
              ),
            ),
          ),
        ),
        const Spacer(),
        if (action != null) action!,
      ]),
    );
  }
}

/// A raised list box with 14 px corners, as on the phone canvases.
class NdMobileCard extends StatelessWidget {
  const NdMobileCard({super.key, required this.child, this.padding = EdgeInsets.zero});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: padding,
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line),
      ),
      child: child,
    );
  }
}

/// Status dot: filled brand when online, hollow when offline, signal ring
/// during a session.
class NdStatusDot extends StatelessWidget {
  const NdStatusDot(this.status, {super.key});
  final NdStatus status;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      width: 10,
      height: 10,
      decoration: switch (status) {
        NdStatus.online => BoxDecoration(color: c.brand, shape: BoxShape.circle),
        NdStatus.offline =>
          BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.muted, width: 2)),
        NdStatus.session => BoxDecoration(
            color: c.signal,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: c.signal.withAlpha(0x55), spreadRadius: 3)],
          ),
      },
    );
  }
}

/// Pill chip with an optional count, used for filters and choices.
class NdPillChip extends StatelessWidget {
  const NdPillChip({super.key, required this.label, required this.selected, required this.onTap, this.count});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: NdPressable(
        onTap: onTap,
        builder: (context, _) => AnimatedContainer(
          duration: NdMotion.toggleDuration,
          curve: NdMotion.enter,
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? c.brandTint : c.surfaceRaised,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? c.brand : c.line),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label,
                style: NdText.body.copyWith(
                  fontSize: 14,
                  color: selected ? c.brand : c.ink,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                )),
            if (count != null) ...[
              const SizedBox(width: 6),
              Text('$count', style: NdText.caption.copyWith(color: selected ? c.brand : c.muted)),
            ],
          ]),
        ),
      ),
    );
  }
}
