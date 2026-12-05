import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Raised card: border, not shadow, gives the shape.
class NdCard extends StatelessWidget {
  const NdCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.line),
      ),
      child: child,
    );
  }
}

/// Small label above a field or value: 12/16 600, sentence case.
class NdLabel extends StatelessWidget {
  const NdLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: NdText.label.copyWith(color: NdColors.of(context).muted));
}

enum NdStatus { online, offline, session }

/// Status is never colour alone: a dot plus the word.
class NdStatusBadge extends StatelessWidget {
  const NdStatusBadge({super.key, required this.status, required this.label});

  final NdStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    late final Color bg;
    late final Color dot;
    switch (status) {
      case NdStatus.online:
        bg = c.brandTint;
        dot = c.brand;
        break;
      case NdStatus.offline:
        bg = c.lineSoft;
        dot = c.muted;
        break;
      case NdStatus.session:
        bg = c.signal.withAlpha(0x33);
        dot = c.signal;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: NdText.caption.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
      ]),
    );
  }
}

/// "Set by <MSP>" lock note for fields the build or the MSP fixed.
class NdLockedNote extends StatelessWidget {
  const NdLockedNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.lock_outline, size: 14, color: c.muted),
      const SizedBox(width: 4),
      Flexible(child: Text(text, style: NdText.caption.copyWith(color: c.muted))),
    ]);
  }
}

/// Empty list: one sentence and, if there is one, the action that fills it.
class NdEmptyState extends StatelessWidget {
  const NdEmptyState({
    super.key,
    required this.icon,
    required this.text,
    this.action,
  });

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: c.lineSoft, borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: c.muted),
        ),
        const SizedBox(height: 16),
        Text(text, textAlign: TextAlign.center, style: NdText.body.copyWith(color: c.muted)),
        if (action != null) ...[const SizedBox(height: 16), action!],
      ]),
    );
  }
}

/// Error strip with a retry action; the text says what failed.
class NdErrorBanner extends StatelessWidget {
  const NdErrorBanner({super.key, required this.text, this.action});
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: c.danger.withAlpha(0x1F),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.danger.withAlpha(0x66)),
      ),
      child: Row(children: [
        Icon(Icons.error_outline, size: 18, color: c.danger),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: NdText.caption.copyWith(color: c.ink))),
        if (action != null) action!,
      ]),
    );
  }
}
