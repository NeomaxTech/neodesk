import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';

/// Hover, focus and press handling shared by NeoDesk controls: Enter/Space
/// activate, the press scales to 0.97 (none with reduced motion), and hover
/// only reports for mouse pointers.
class NdPressable extends StatefulWidget {
  const NdPressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.semanticLabel,
    this.tooltip,
    this.scale = true,
    this.cursor = SystemMouseCursors.click,
  });

  final VoidCallback? onTap;
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;
  final String? semanticLabel;
  final String? tooltip;
  final bool scale;
  final MouseCursor cursor;

  @override
  State<NdPressable> createState() => _NdPressableState();
}

class _NdPressableState extends State<NdPressable> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onTap != null;

  @override
  Widget build(BuildContext context) {
    final states = <WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (_hovered && _enabled) WidgetState.hovered,
      if (_focused) WidgetState.focused,
      if (_pressed && _enabled) WidgetState.pressed,
    };
    final reduced = NdMotion.reduced(context);
    Widget child = widget.builder(context, states);
    if (widget.scale && !reduced) {
      child = AnimatedScale(
        scale: _pressed && _enabled ? NdMotion.pressScale : 1,
        duration: NdMotion.pressDuration,
        curve: Curves.easeOut,
        child: child,
      );
    }
    child = FocusableActionDetector(
      enabled: _enabled,
      mouseCursor: _enabled ? widget.cursor : SystemMouseCursors.basic,
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
          widget.onTap?.call();
          return null;
        }),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
        onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
        onTap: widget.onTap,
        child: child,
      ),
    );
    child = Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: child,
    );
    if (widget.tooltip != null) {
      child = Tooltip(message: widget.tooltip!, child: child);
    }
    return child;
  }
}

/// Keyboard focus ring used by every NeoDesk control: signal amber, 2 px,
/// drawn 3 px outside the control so the layout does not move.
Widget ndWithFocusRing({
  required bool focused,
  required NdColors c,
  required double radius,
  required Widget child,
}) {
  return Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      if (focused)
        Positioned(
          left: -3,
          top: -3,
          right: -3,
          bottom: -3,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius + 3),
                border: Border.all(color: c.signal, width: 2),
              ),
            ),
          ),
        ),
    ],
  );
}
