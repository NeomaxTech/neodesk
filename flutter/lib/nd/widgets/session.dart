import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'basics.dart';
import 'pressable.dart';

/// Company check from /api/nd/connection-check: verified, or a scam warning.
class NdTrustCard extends StatelessWidget {
  const NdTrustCard({
    super.key,
    required this.verified,
    required this.title,
    this.lines = const [],
  });

  final bool verified;
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final accent = verified ? c.brand : c.danger;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: verified ? c.brandTint : c.danger.withAlpha(0x1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: verified ? c.brandTint : c.danger.withAlpha(0x66)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(verified ? Icons.verified_outlined : Icons.warning_amber_rounded,
            size: 22, color: accent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
            for (final l in lines) ...[
              const SizedBox(height: 4),
              Text(l, style: NdText.caption.copyWith(color: c.ink)),
            ],
          ]),
        ),
      ]),
    );
  }
}

class NdPermission {
  const NdPermission({
    required this.title,
    this.hint,
    this.icon,
    this.required = false,
  });

  final String title;
  final String? hint;
  final IconData? icon;

  /// Always granted (seeing the screen); shown checked and locked.
  final bool required;
}

/// "What to allow" checklist on the connection request.
class NdPermissionList extends StatelessWidget {
  const NdPermissionList({
    super.key,
    required this.items,
    required this.values,
    required this.onChanged,
    this.requiredLabel,
  });

  final List<NdPermission> items;
  final List<bool> values;
  final void Function(int index, bool value) onChanged;
  final String? requiredLabel;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.line),
      ),
      child: Column(children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: c.lineSoft),
          _PermissionTile(
            item: items[i],
            value: items[i].required || values[i],
            requiredLabel: requiredLabel,
            onChanged: items[i].required ? null : (v) => onChanged(i, v),
          ),
        ],
      ]),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.item,
    required this.value,
    required this.onChanged,
    this.requiredLabel,
  });

  final NdPermission item;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? requiredLabel;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Semantics(
      checked: value,
      child: NdPressable(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        semanticLabel: item.title,
        scale: false,
        cursor: onChanged == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
        builder: (context, states) {
          final hovered = states.contains(WidgetState.hovered);
          return Container(
            color: hovered ? c.select : Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _Check(value: value, locked: onChanged == null, focused: states.contains(WidgetState.focused)),
              const SizedBox(width: 12),
              if (item.icon != null) ...[
                Icon(item.icon, size: 20, color: c.muted),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.title, style: NdText.body.copyWith(color: c.ink)),
                  if (item.hint != null)
                    Text(item.hint!, style: NdText.caption.copyWith(color: c.muted)),
                ]),
              ),
              if (item.required && requiredLabel != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 2),
                  child: NdLockedNote(requiredLabel!),
                ),
            ]),
          );
        },
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.value, required this.locked, required this.focused});
  final bool value;
  final bool locked;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final fill = value ? (locked ? c.muted : c.brand) : c.surfaceRaised;
    return Padding(
      padding: const EdgeInsets.only(top: 1),
      child: ndWithFocusRing(
        focused: focused,
        c: c,
        radius: 4,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: value ? fill : c.line, width: 1.5),
          ),
          child: value ? Icon(Icons.check_rounded, size: 16, color: c.onBrand) : null,
        ),
      ),
    );
  }
}

/// Session timer on signal amber. Counts up from [since] (or shows [elapsed]).
class NdSessionTimer extends StatefulWidget {
  const NdSessionTimer({super.key, this.since, this.elapsed, this.semanticPrefix});

  final DateTime? since;
  final Duration? elapsed;
  final String? semanticPrefix;

  @override
  State<NdSessionTimer> createState() => _NdSessionTimerState();
}

class _NdSessionTimerState extends State<NdSessionTimer> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.since != null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String format(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(h > 0 ? 2 : 1, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final d = widget.since != null
        ? DateTime.now().difference(widget.since!)
        : (widget.elapsed ?? Duration.zero);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = format(d);
    return Semantics(
      label: widget.semanticPrefix == null ? text : '${widget.semanticPrefix} $text',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: c.signal, borderRadius: BorderRadius.circular(4)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.circle, size: 8, color: dark ? c.onBrand : c.ink),
          const SizedBox(width: 6),
          Text(text, style: NdText.data.copyWith(
              color: dark ? c.onBrand : c.ink, fontWeight: FontWeight.w500)),
        ]),
      ),
    );
  }
}

class NdEvent {
  const NdEvent({required this.time, required this.text, this.detail, this.action});
  final String time;
  final String text;
  final String? detail;
  final Widget? action;
}

/// "What is happening": time-stamped events, newest last.
class NdEventLog extends StatelessWidget {
  const NdEventLog({super.key, required this.events});
  final List<NdEvent> events;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final e in events)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 48,
              child: Text(e.time, style: NdText.data.copyWith(color: c.muted)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.text, style: NdText.body.copyWith(color: c.ink)),
                if (e.detail != null)
                  Text(e.detail!, style: NdText.data.copyWith(color: c.muted)),
                if (e.action != null) ...[const SizedBox(height: 8), e.action!],
              ]),
            ),
          ]),
        ),
    ]);
  }
}
