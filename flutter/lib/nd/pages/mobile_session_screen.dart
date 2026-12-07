import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'mobile_active_screen.dart' show NdChatLine, NdChatBubble;

/// Narrow bar above the remote screen on the phone: end, device, control
/// state, latency and route, chat.
class NdMobileSessionTopBar extends StatelessWidget {
  const NdMobileSessionTopBar({
    super.key,
    required this.name,
    required this.control,
    required this.onEnd,
    required this.onChat,
    this.latency,
    this.direct,
    this.connecting = false,
    this.unread = 0,
    this.chatOpen = false,
    this.onFiles,
  });

  /// Below the status bar.
  static const double height = 52;

  final String name;
  final bool control;
  final String? latency;
  final bool? direct;
  final bool connecting;
  final VoidCallback onEnd;
  final VoidCallback? onChat;
  final int unread;
  final bool chatOpen;

  /// Leaves the screen for file transfer; null hides it.
  final VoidCallback? onFiles;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final parts = <String>[
      if (connecting) mo.sessConnecting else (control ? mo.sessYouControl : mo.sessViewOnly),
      if (!connecting && latency != null && latency!.isNotEmpty) NdStrings.fill(mo.sessMs, {'ms': latency!}),
      if (!connecting && direct != null) direct! ? mo.sessDirect : mo.sessRelay,
    ];
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: height,
          child: Row(children: [
            const SizedBox(width: 4),
            NdIconButton(icon: Icons.close_rounded, semanticLabel: mo.sessEnd, onPressed: onEnd, bordered: false),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                  Row(children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: !connecting && control ? c.signal : c.muted,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(parts.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NdText.caption.copyWith(color: c.muted)),
                    ),
                  ]),
                ],
              ),
            ),
            if (onFiles != null) ...[
              const SizedBox(width: 4),
              NdIconButton(icon: Icons.folder_outlined, semanticLabel: mo.sessFiles, onPressed: onFiles, bordered: false),
            ],
            if (onChat != null)
              Padding(
                padding: EdgeInsets.only(left: onFiles != null ? 0 : 8, right: 8),
                child: _ChatPill(unread: unread, open: chatOpen, onTap: onChat!),
              ),
          ]),
        ),
      ),
    );
  }
}

class _ChatPill extends StatelessWidget {
  const _ChatPill({required this.unread, required this.open, required this.onTap});
  final int unread;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    return Semantics(
      button: true,
      selected: open,
      label: unread > 0 ? NdStrings.fill(mo.sessChatUnread, {'n': '$unread'}) : mo.sessChatLabel,
      excludeSemantics: true,
      child: NdPressable(
        onTap: onTap,
        builder: (context, _) => AnimatedContainer(
          duration: NdMotion.toggleDuration,
          curve: NdMotion.enter,
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: open ? c.brandTint : c.surfaceRaised,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: open ? c.brand : c.line),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.chat_bubble_outline_rounded, size: 18, color: open ? c.brand : c.ink),
            const SizedBox(width: 6),
            Text(mo.sessChat,
                style: NdText.caption.copyWith(color: open ? c.brand : c.ink, fontWeight: FontWeight.w600)),
            if (unread > 0) ...[
              const SizedBox(width: 6),
              Container(
                constraints: const BoxConstraints(minWidth: 20),
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.brand, borderRadius: BorderRadius.circular(999)),
                child: Text('$unread', style: NdText.label.copyWith(color: c.onBrand, fontWeight: FontWeight.w600)),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

/// A 52×52 tool on the session bar.
class _Tool extends StatelessWidget {
  const _Tool({
    required this.label,
    required this.onTap,
    this.icon,
    this.caption,
    this.text,
    this.active = false,
    this.toggle = false,
    this.size = 52,
  });

  final double size;
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Small word under the icon.
  final String? caption;

  /// Text instead of an icon (Ctrl Alt Del in three lines).
  final String? text;
  final bool active;

  /// Announce as a toggle with [active] as its state.
  final bool toggle;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final enabled = onTap != null;
    final fg = !enabled ? c.muted.withAlpha(0x88) : (active ? c.brand : c.ink);
    return Semantics(
      button: true,
      toggled: toggle ? active : null,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: NdPressable(
        onTap: onTap,
        builder: (context, _) => AnimatedContainer(
          duration: NdMotion.toggleDuration,
          curve: NdMotion.enter,
          width: size,
          height: 52,
          decoration: BoxDecoration(
            color: active ? c.brandTint : c.surfaceRaised,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: active ? c.brand : c.line),
          ),
          child: Center(
            child: text != null
                ? Text(text!.replaceAll(' ', '\n'),
                    textAlign: TextAlign.center,
                    style: NdText.label.copyWith(fontSize: 10, height: 12 / 10, color: fg, fontWeight: FontWeight.w600))
                : Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(icon, size: 22, color: fg),
                    if (caption != null)
                      Text(caption!,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: NdText.label.copyWith(fontSize: 10, height: 12 / 10, color: fg)),
                  ]),
          ),
        ),
      ),
    );
  }
}

/// The bar under the remote screen: input mode, keyboard, view only,
/// Ctrl+Alt+Del, display, more, hide.
class NdMobileSessionToolbar extends StatelessWidget {
  const NdMobileSessionToolbar({
    super.key,
    required this.mouse,
    required this.viewOnly,
    required this.onHide,
    this.onMode,
    this.onKeyboard,
    this.onViewOnly,
    this.onCtrlAltDel,
    this.onDisplay,
    this.onMore,
    this.onAndroidKeys,
    this.hint,
  });

  final bool mouse;
  final bool viewOnly;
  final VoidCallback? onMode;
  final VoidCallback? onKeyboard;
  final VoidCallback? onViewOnly;
  final VoidCallback? onCtrlAltDel;
  final VoidCallback? onDisplay;
  final VoidCallback? onMore;

  /// Back, home and recents when the far side is an Android phone.
  final VoidCallback? onAndroidKeys;
  final VoidCallback onHide;

  /// How gestures work in the current mode, shown after switching.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AnimatedSize(
            duration: NdMotion.enterDuration,
            curve: NdMotion.enter,
            child: hint == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(hint!, style: NdText.caption.copyWith(color: c.muted)),
                    ),
                  ),
          ),
          LayoutBuilder(builder: (context, box) {
            final specs = <(String, IconData?, String?, String?, bool, bool, VoidCallback?)>[
              if (onMode != null)
                (
                  mouse ? mo.sessModeMouseLabel : mo.sessModeTouchLabel,
                  mouse ? Icons.mouse_outlined : Icons.touch_app_outlined,
                  mouse ? mo.sessModeMouse : mo.sessModeTouch,
                  null,
                  false,
                  false,
                  onMode,
                ),
              if (onKeyboard != null) (mo.sessKeyboard, Icons.keyboard_outlined, null, null, false, false, onKeyboard),
              if (onViewOnly != null) (mo.sessViewToggle, Icons.visibility_outlined, null, null, viewOnly, true, onViewOnly),
              if (onAndroidKeys != null) (mo.sessAndroidKeys, Icons.apps_rounded, null, null, false, false, onAndroidKeys),
              if (onCtrlAltDel != null) (mo.sessCadLabel, null, null, mo.sessCad, false, false, onCtrlAltDel),
              if (onDisplay != null) (mo.sessDisplay, Icons.tv_outlined, null, null, false, false, onDisplay),
              if (onMore != null) (mo.sessMore, Icons.more_horiz_rounded, null, null, false, false, onMore),
              (mo.sessHideBar, Icons.expand_more_rounded, null, null, false, false, onHide),
            ];
            const gap = 6.0;
            final n = specs.length;
            final fit = (box.maxWidth - 24 - gap * (n - 1)) / n;
            final size = fit.clamp(44.0, 52.0);
            final row = Row(
              mainAxisAlignment: fit >= 44 ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
              children: [
                for (var i = 0; i < n; i++) ...[
                  if (i > 0 && fit < 44) const SizedBox(width: gap),
                  _Tool(
                    label: specs[i].$1,
                    icon: specs[i].$2,
                    caption: specs[i].$3,
                    text: specs[i].$4,
                    active: specs[i].$5,
                    toggle: specs[i].$6,
                    onTap: specs[i].$7,
                    size: size,
                  ),
                ],
              ],
            );
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: fit >= 44 ? row : SingleChildScrollView(scrollDirection: Axis.horizontal, child: row),
            );
          }),
        ]),
      ),
    );
  }
}

/// The last message from the client, over the screen while the chat is shut.
class NdMobileChatToast extends StatelessWidget {
  const NdMobileChatToast({super.key, required this.name, required this.text, required this.onTap});
  final String name;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Semantics(
      liveRegion: true,
      button: true,
      child: NdPressable(
        onTap: onTap,
        builder: (context, _) => Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: BoxDecoration(
            color: c.surfaceRaised,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.line),
            boxShadow: [BoxShadow(color: Colors.black.withAlpha(0x24), blurRadius: 16, offset: const Offset(0, 4))],
          ),
          child: Row(children: [
            Icon(Icons.chat_bubble_outline_rounded, size: 18, color: c.brand),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: '$name: ', style: const TextStyle(fontWeight: FontWeight.w600)),
                  TextSpan(text: text),
                ]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: NdText.body.copyWith(color: c.ink),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Chat with the client in a sheet: messages, quick replies, input.
class NdMobileTechChat extends StatelessWidget {
  const NdMobileTechChat({
    super.key,
    required this.name,
    required this.messages,
    required this.controller,
    required this.onSend,
    required this.onQuick,
    this.focus,
  });

  final String name;

  /// Oldest first.
  final List<NdChatLine> messages;
  final TextEditingController controller;
  final VoidCallback onSend;
  final ValueChanged<String> onQuick;
  final FocusNode? focus;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final quick = [mo.sessQuick1, mo.sessQuick2, mo.sessQuick3, mo.sessQuick4];
    return Material(
      color: c.surfaceRaised,
      child: SafeArea(
        top: false,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 8),
              width: 36,
              height: 4,
              decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Semantics(header: true, child: Text(mo.sessChatLabel, style: NdText.heading.copyWith(color: c.ink))),
              Text(NdStrings.fill(mo.sessChatSees, {'name': name}), style: NdText.caption.copyWith(color: c.muted)),
            ]),
          ),
          Divider(height: 1, thickness: 1, color: c.lineSoft),
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(mo.sessChatEmpty,
                          textAlign: TextAlign.center, style: NdText.body.copyWith(color: c.muted)),
                    ),
                  )
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    itemCount: messages.length,
                    itemBuilder: (context, i) => NdChatBubble(line: messages[messages.length - 1 - i]),
                  ),
          ),
          Semantics(
            label: mo.sessQuickLabel,
            container: true,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: Row(children: [
                for (final q in quick) ...[
                  NdPressable(
                    onTap: () => onQuick(q),
                    semanticLabel: q,
                    builder: (context, _) => Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: c.line),
                      ),
                      child: Text(q, style: NdText.caption.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Row(children: [
              Expanded(
                child: Semantics(
                  label: mo.sessChatPlaceholder,
                  child: TextField(
                    controller: controller,
                    focusNode: focus,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
                    style: NdText.body.copyWith(color: c.ink),
                    decoration: InputDecoration(
                      hintText: mo.sessChatPlaceholder,
                      isDense: true,
                      filled: true,
                      fillColor: c.surface,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.line)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.line)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.brand, width: 2)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              NdButton(label: mo.chatSend, onPressed: onSend),
            ]),
          ),
        ]),
      ),
    );
  }
}
