import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'file_offer.dart';
import 'mobile_consent_screen.dart' show NdAvatar;

enum NdActiveTab { chat, log }

class NdChatLine {
  const NdChatLine({required this.mine, required this.text, required this.time});
  final bool mine;
  final String text;
  final String time;
}

/// The phone while someone is connected: who and what they may do, take
/// back control, stop, chat and the event log. Framed in signal amber.
class NdMobileActiveView extends StatelessWidget {
  const NdMobileActiveView({
    super.key,
    required this.name,
    required this.control,
    required this.tab,
    required this.onTab,
    required this.messages,
    required this.chatController,
    required this.onSend,
    required this.events,
    required this.onStop,
    this.since,
    this.filesOnly = false,
    this.onToggleControl,
    this.unread = 0,
    this.chatFocus,
    this.onSendFile,
    this.outgoing,
    this.onHideOutgoing,
  });

  final String name;

  /// The technician may tap and type now.
  final bool control;
  final DateTime? since;
  final bool filesOnly;
  final NdActiveTab tab;
  final ValueChanged<NdActiveTab> onTab;

  /// Oldest first.
  final List<NdChatLine> messages;
  final TextEditingController chatController;
  final VoidCallback? onSend;
  final List<NdEvent> events;
  final VoidCallback onStop;

  /// Null when control can't be taken (view only, files, or locked by the build).
  final VoidCallback? onToggleControl;
  final int unread;
  final FocusNode? chatFocus;

  /// Null when files can't be sent in this session.
  final VoidCallback? onSendFile;
  final NdOutgoingFile? outgoing;
  final VoidCallback? onHideOutgoing;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final title = filesOnly
        ? NdStrings.fill(mo.activeFiles, {'name': name})
        : NdStrings.fill(control ? mo.activeControls : mo.activeViews, {'name': name});
    return Container(
      decoration: BoxDecoration(border: Border.all(color: c.signal, width: 5)),
      child: Material(
        color: c.surface,
        child: SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                NdAvatar(name, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(title, style: NdText.heading.copyWith(color: c.ink)),
                  ),
                ),
                const SizedBox(width: 8),
                NdSessionTimer(since: since, semanticPrefix: NdL.s.sessionTime),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(mo.activeHint, style: NdText.caption.copyWith(color: c.muted)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (onToggleControl != null) ...[
                  NdButton(
                    label: control ? mo.activeTake : mo.activeGive,
                    icon: control ? Icons.pan_tool_outlined : Icons.touch_app_outlined,
                    variant: NdButtonVariant.secondary,
                    size: NdButtonSize.large,
                    expand: true,
                    onPressed: onToggleControl,
                  ),
                  const SizedBox(height: 8),
                ],
                NdButton(
                  label: mo.activeStop,
                  icon: Icons.stop_circle_outlined,
                  variant: NdButtonVariant.danger,
                  size: NdButtonSize.large,
                  expand: true,
                  onPressed: onStop,
                ),
              ]),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: NdMotion.enter,
              alignment: Alignment.topCenter,
              child: outgoing == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: NdOutgoingFileCard(
                        name: outgoing!.name,
                        stage: outgoing!.stage,
                        progress: outgoing!.progress,
                        onHide: onHideOutgoing,
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: NdSegmented<NdActiveTab>(
                segments: [
                  NdSegment(NdActiveTab.chat, unread > 0 ? '${mo.activeTabChat} · $unread' : mo.activeTabChat),
                  NdSegment(NdActiveTab.log, mo.activeTabLog),
                ],
                value: tab,
                onChanged: onTab,
              ),
            ),
            Expanded(
              child: tab == NdActiveTab.chat
                  ? _Chat(
                      messages: messages,
                      controller: chatController,
                      onSend: onSend,
                      focus: chatFocus,
                      onSendFile: onSendFile,
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [NdEventLog(events: events)],
                    ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Chat extends StatelessWidget {
  const _Chat({required this.messages, required this.controller, required this.onSend, this.focus, this.onSendFile});
  final List<NdChatLine> messages;
  final TextEditingController controller;
  final VoidCallback? onSend;
  final FocusNode? focus;
  final VoidCallback? onSendFile;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: messages.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(mo.chatEmpty,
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
      Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
        padding: EdgeInsets.fromLTRB(onSendFile == null ? 12 : 4, 8, 12, 8),
        child: Row(children: [
          if (onSendFile != null)
            IconButton(
              onPressed: onSendFile,
              tooltip: mo.sendFile,
              icon: Icon(Icons.attach_file_rounded, color: c.muted),
            ),
          Expanded(
            child: Semantics(
              label: mo.chatLabel,
              child: TextField(
              controller: controller,
              focusNode: focus,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: onSend == null ? null : (_) => onSend!(),
              style: NdText.body.copyWith(color: c.ink),
              decoration: InputDecoration(
                hintText: mo.chatPlaceholder,
                isDense: true,
                filled: true,
                fillColor: c.surfaceRaised,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.line)),
                enabledBorder:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.line)),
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
    ]);
  }
}

class NdChatBubble extends StatelessWidget {
  const NdChatBubble({super.key, required this.line});
  final NdChatLine line;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mine = line.mine;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                decoration: BoxDecoration(
                  color: mine ? c.brandTint : c.surfaceRaised,
                  border: mine ? null : Border.all(color: c.line),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(14),
                    topRight: const Radius.circular(14),
                    bottomLeft: Radius.circular(mine ? 14 : 4),
                    bottomRight: Radius.circular(mine ? 4 : 14),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    SelectableText(line.text, style: NdText.body.copyWith(color: c.ink)),
                    const SizedBox(height: 2),
                    Text(mine ? '${NdL.mo.chatYou} · ${line.time}' : line.time,
                        style: NdText.label.copyWith(color: c.muted)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// After the session: what happened, and Done.
class NdMobileEndedView extends StatelessWidget {
  const NdMobileEndedView({super.key, required this.summary, required this.onDone});
  final String summary;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    return Material(
      color: c.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Spacer(),
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: c.brandTint, shape: BoxShape.circle),
                child: Icon(Icons.check_rounded, size: 34, color: c.brand),
              ),
            ),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(mo.activeEnded,
                  textAlign: TextAlign.center,
                  style: NdText.title.copyWith(fontSize: 24, height: 32 / 24, color: c.ink)),
            ),
            const SizedBox(height: 8),
            Text(mo.activeEndedText, textAlign: TextAlign.center, style: NdText.body.copyWith(color: c.muted)),
            const SizedBox(height: 8),
            Text(summary, textAlign: TextAlign.center, style: NdText.data.copyWith(color: c.muted)),
            const Spacer(),
            NdButton(label: NdL.mo.done, size: NdButtonSize.large, expand: true, onPressed: onDone),
          ]),
        ),
      ),
    );
  }
}
