import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';
import 'basics.dart';
import 'button.dart';
import 'pressable.dart';

/// `1482913077` → `1 482 913 077`, grouped in threes from the right like a number.
/// IDs with letters (custom IDs) stay as they are.
String ndFormatId(String id) {
  final raw = id.replaceAll(' ', '');
  if (!RegExp(r'^\d+$').hasMatch(raw)) return raw;
  final b = StringBuffer();
  for (var i = 0; i < raw.length; i++) {
    if (i > 0 && (raw.length - i) % 3 == 0) b.write(' ');
    b.write(raw[i]);
  }
  return b.toString();
}

String ndRawId(String id) => id.replaceAll(' ', '');

/// Groups an ID in threes while typing; the caret stays put.
TextInputFormatter ndIdInputFormatter() => _IdGroupingFormatter();

class _IdGroupingFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final formatted = ndFormatId(newValue.text);
    if (formatted == newValue.text) return newValue;
    // Keep the caret after the same number of non-space characters.
    final before = newValue.selection.baseOffset < 0
        ? newValue.text.length
        : newValue.selection.baseOffset;
    final significant = ndRawId(newValue.text.substring(0, before.clamp(0, newValue.text.length))).length;
    var pos = 0;
    var seen = 0;
    while (pos < formatted.length && seen < significant) {
      if (formatted[pos] != ' ') seen++;
      pos++;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: pos),
    );
  }
}

/// Remote ID input: mono 22 px, groups of three, Enter connects, paste button.
class NdIdField extends StatefulWidget {
  const NdIdField({
    super.key,
    required this.controller,
    required this.label,
    required this.pasteLabel,
    this.onSubmitted,
    this.focusNode,
  });

  final TextEditingController controller;
  final String label;
  final String pasteLabel;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  @override
  State<NdIdField> createState() => _NdIdFieldState();
}

class _NdIdFieldState extends State<NdIdField> {
  late final FocusNode _focus = widget.focusNode ?? FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  void _onFocus() => setState(() {});

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    final formatted = ndFormatId(text);
    widget.controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final focused = _focus.hasFocus;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      NdLabel(widget.label),
      const SizedBox(height: 8),
      AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 52,
        padding: const EdgeInsets.only(left: 16, right: 4),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: focused ? c.brand : c.line, width: focused ? 1.5 : 1),
        ),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              inputFormatters: [_IdGroupingFormatter()],
              onSubmitted: widget.onSubmitted == null
                  ? null
                  : (v) => widget.onSubmitted!(ndRawId(v)),
              textInputAction: TextInputAction.go,
              keyboardType: TextInputType.visiblePassword,
              autocorrect: false,
              enableSuggestions: false,
              cursorColor: c.brand,
              style: NdText.deviceId.copyWith(fontSize: 22, height: 1.2, color: c.ink),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: '0 000 000 000',
                hintStyle: NdText.deviceId.copyWith(fontSize: 22, height: 1.2, color: c.line),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          NdIconButton(
            icon: Icons.content_paste_rounded,
            semanticLabel: widget.pasteLabel,
            onPressed: _paste,
            bordered: false,
          ),
        ]),
      ),
    ]);
  }
}

/// Own ID, large mono, with a copy button that confirms for 2 s.
class NdIdDisplay extends StatefulWidget {
  const NdIdDisplay({
    super.key,
    required this.id,
    required this.label,
    required this.copyLabel,
    required this.copiedLabel,
  });

  final String id;
  final String label;
  final String copyLabel;
  final String copiedLabel;

  @override
  State<NdIdDisplay> createState() => _NdIdDisplayState();
}

class _NdIdDisplayState extends State<NdIdDisplay> {
  bool _copied = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: ndRawId(widget.id)));
    _timer?.cancel();
    setState(() => _copied = true);
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      NdLabel(widget.label),
      const SizedBox(height: 4),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          SelectableText(ndFormatId(widget.id), style: NdText.deviceId.copyWith(color: c.ink)),
          _CopyChip(
            copied: _copied,
            copyLabel: widget.copyLabel,
            copiedLabel: widget.copiedLabel,
            onTap: _copy,
          ),
        ],
      ),
    ]);
  }
}

class _CopyChip extends StatelessWidget {
  const _CopyChip({
    required this.copied,
    required this.copyLabel,
    required this.copiedLabel,
    required this.onTap,
  });

  final bool copied;
  final String copyLabel;
  final String copiedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return NdPressable(
      onTap: onTap,
      semanticLabel: copied ? copiedLabel : copyLabel,
      builder: (context, states) => ndWithFocusRing(
        focused: states.contains(WidgetState.focused),
        c: c,
        radius: 8,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: copied
                ? c.brandTint
                : (states.contains(WidgetState.hovered) ? c.select : c.surfaceRaised),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: copied ? c.brandTint : c.line),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(copied ? Icons.check_rounded : Icons.copy_rounded,
                size: 16, color: copied ? c.brand : c.ink),
            const SizedBox(width: 6),
            Text(copied ? copiedLabel : copyLabel,
                style: NdText.caption.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}

/// One-time password: mono 20 px, show/hide and "new password".
class NdPasswordDisplay extends StatefulWidget {
  const NdPasswordDisplay({
    super.key,
    required this.password,
    required this.label,
    required this.showLabel,
    required this.hideLabel,
    required this.refreshLabel,
    this.onRefresh,
    this.hint,
  });

  final String password;
  final String label;
  final String showLabel;
  final String hideLabel;
  final String refreshLabel;
  final VoidCallback? onRefresh;
  final String? hint;

  @override
  State<NdPasswordDisplay> createState() => _NdPasswordDisplayState();
}

class _NdPasswordDisplayState extends State<NdPasswordDisplay> {
  bool _visible = true;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final shown = _visible ? widget.password : '•' * widget.password.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      NdLabel(widget.label),
      const SizedBox(height: 4),
      Row(children: [
        Expanded(
          child: Text(shown,
              style: NdText.deviceId.copyWith(fontSize: 20, height: 28 / 20, color: c.ink)),
        ),
        NdIconButton(
          icon: _visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          semanticLabel: _visible ? widget.hideLabel : widget.showLabel,
          onPressed: () => setState(() => _visible = !_visible),
          size: 36,
          bordered: false,
        ),
        const SizedBox(width: 4),
        NdIconButton(
          icon: Icons.refresh_rounded,
          semanticLabel: widget.refreshLabel,
          onPressed: widget.onRefresh,
          size: 36,
        ),
      ]),
      if (widget.hint != null) ...[
        const SizedBox(height: 8),
        Text(widget.hint!, style: NdText.caption.copyWith(color: c.muted)),
      ],
    ]);
  }
}
