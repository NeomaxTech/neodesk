import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'pressable.dart';

enum NdButtonVariant { primary, secondary, danger, ghost }

enum NdButtonSize {
  small(36),
  medium(40),
  large(48);

  const NdButtonSize(this.height);
  final double height;
}

/// NeoDesk button. Height 36/40/48; side padding is never below 12 (16 from
/// 40 px up), also when the button stretches to full width.
class NdButton extends StatelessWidget {
  const NdButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = NdButtonVariant.primary,
    this.size = NdButtonSize.medium,
    this.icon,
    this.expand = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final NdButtonVariant variant;
  final NdButtonSize size;
  final IconData? icon;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final padding = size.height >= 40 ? 16.0 : 12.0;
    return NdPressable(
      onTap: onPressed,
      semanticLabel: semanticLabel ?? label,
      builder: (context, states) {
        final disabled = states.contains(WidgetState.disabled);
        final hovered = states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        Color bg;
        Color fg;
        Color? border;
        switch (variant) {
          case NdButtonVariant.primary:
            bg = disabled ? c.line : (hovered ? c.brandHover : c.brand);
            fg = disabled ? c.muted : c.onBrand;
            break;
          case NdButtonVariant.secondary:
            bg = hovered ? c.select : c.surfaceRaised;
            fg = disabled ? c.muted : c.ink;
            border = c.line;
            break;
          case NdButtonVariant.danger:
            bg = disabled ? c.line : c.danger;
            if (hovered && !disabled) bg = Color.alphaBlend(c.ink.withAlpha(0x22), c.danger);
            fg = disabled ? c.muted : c.onDanger;
            break;
          case NdButtonVariant.ghost:
            bg = hovered ? c.select : Colors.transparent;
            fg = disabled ? c.muted : c.brand;
            break;
        }
        final text = Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: NdText.body.copyWith(
            color: fg,
            fontWeight: variant == NdButtonVariant.secondary
                ? FontWeight.w500
                : FontWeight.w600,
            height: 1.2,
          ),
        );
        final content = Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 8),
            ],
            Flexible(child: text),
          ],
        );
        return ndWithFocusRing(
          focused: states.contains(WidgetState.focused),
          c: c,
          radius: 8,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            constraints: BoxConstraints(minHeight: size.height),
            padding: EdgeInsets.symmetric(horizontal: padding),
            alignment: expand ? Alignment.center : null,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
              border: border == null ? null : Border.all(color: border),
            ),
            child: content,
          ),
        );
      },
    );
  }
}

/// Square icon button (44×44 by default) with a required semantic label.
class NdIconButton extends StatelessWidget {
  const NdIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.size = 44,
    this.bordered = true,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final double size;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return NdPressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      tooltip: semanticLabel,
      builder: (context, states) {
        final hovered = states.contains(WidgetState.hovered);
        final disabled = states.contains(WidgetState.disabled);
        return ndWithFocusRing(
          focused: states.contains(WidgetState.focused),
          c: c,
          radius: 8,
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hovered ? c.select : (bordered ? c.surfaceRaised : null),
              borderRadius: BorderRadius.circular(8),
              border: bordered ? Border.all(color: c.line) : null,
            ),
            child: Icon(icon, size: 20, color: disabled ? c.muted : c.ink),
          ),
        );
      },
    );
  }
}
