import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'mobile_share_screen.dart' show NdMobileAside;

/// Two letters for an avatar: first letters of the first two words.
String ndInitials(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return '?';
  final a = words.first.characters.first;
  final b = words.length > 1 ? words[1].characters.first : '';
  return (a + b).toUpperCase();
}

class NdAvatar extends StatelessWidget {
  const NdAvatar(this.name, {super.key, this.size = 56});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.brandTint, shape: BoxShape.circle),
        child: Text(ndInitials(name),
            style: NdText.heading.copyWith(fontSize: size * 0.36, height: 1, color: c.brand)),
      ),
    );
  }
}

/// The phone's full-screen connection request: who, company check, what to
/// allow, and Allow / Decline with a countdown.
class NdMobileConsentView extends StatelessWidget {
  const NdMobileConsentView({
    super.key,
    required this.name,
    required this.peerId,
    required this.control,
    required this.files,
    required this.onControl,
    required this.onFiles,
    required this.onAllow,
    required this.onDecline,
    this.org,
    this.verified,
    this.filesOnly = false,
    this.showPermissions = true,
    this.secondsLeft,
    this.onClose,
  });

  final String name;
  final String peerId;
  final bool control;
  final bool files;
  final ValueChanged<bool>? onControl;
  final ValueChanged<bool>? onFiles;

  /// Null when the phone only accepts a password.
  final VoidCallback? onAllow;
  final VoidCallback onDecline;

  /// Technician's company, once the connection check knows it.
  final String? org;

  /// Company check; null until /api/nd/connection-check exists.
  final bool? verified;
  final bool filesOnly;
  final bool showPermissions;
  final int? secondsLeft;

  /// Puts the request away without answering; it stays on "My screen".
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final s = NdL.s;
    return Material(
      color: c.surface,
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (onClose != null)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: NdIconButton(
                  icon: Icons.close_rounded,
                  semanticLabel: s.close,
                  onPressed: onClose,
                  bordered: false,
                ),
              ),
            ),
          Expanded(
            child: ListView(padding: EdgeInsets.fromLTRB(20, onClose == null ? 20 : 0, 20, 16), children: [
              Semantics(
                header: true,
                child: Text(filesOnly ? mo.consentFilesTitle : mo.consentTitle,
                    style: NdText.title.copyWith(fontSize: 24, height: 32 / 24, color: c.ink)),
              ),
              const SizedBox(height: 20),
              Row(children: [
                NdAvatar(name),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: NdText.heading.copyWith(color: c.ink)),
                    if (org != null && org!.isNotEmpty)
                      Text(org!, style: NdText.body.copyWith(color: c.muted)),
                    Text(NdStrings.fill(mo.consentFrom, {'id': ndFormatId(peerId).replaceAll(' ', '\u00A0')}),
                        style: NdText.caption.copyWith(color: c.muted)),
                  ]),
                ),
              ]),
              if (verified != null) ...[
                const SizedBox(height: 16),
                NdTrustCard(
                  verified: verified!,
                  title: verified! ? NdL.m.firstVerified : mo.consentUnverified,
                  lines: verified! ? const [] : [mo.consentUnverifiedText],
                ),
              ],
              if (showPermissions && !filesOnly) ...[
                const SizedBox(height: 20),
                Semantics(
                  header: true,
                  child: Text(mo.consentWhat, style: NdText.heading.copyWith(color: c.ink)),
                ),
                const SizedBox(height: 10),
                NdPermissionList(
                  items: [
                    NdPermission(title: mo.consentScreen, hint: mo.consentScreenHint, required: true),
                    NdPermission(title: mo.consentControl, hint: mo.consentControlHint),
                    NdPermission(title: mo.consentFiles, hint: mo.consentFilesHint),
                  ],
                  values: [true, control, files],
                  onChanged: (i, v) {
                    if (i == 1) onControl?.call(v);
                    if (i == 2) onFiles?.call(v);
                  },
                ),
              ],
              const SizedBox(height: 16),
              NdMobileAside(mo.consentScam),
              if (onAllow == null) ...[
                const SizedBox(height: 12),
                Text(mo.consentPasswordOnly, style: NdText.caption.copyWith(color: c.muted)),
              ],
            ]),
          ),
          Container(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (onAllow != null) ...[
                NdButton(label: mo.consentAllow, size: NdButtonSize.large, expand: true, onPressed: onAllow),
                const SizedBox(height: 8),
              ],
              NdButton(
                label: secondsLeft == null
                    ? mo.consentDecline
                    : NdStrings.fill(mo.consentDeclineIn, {'s': '$secondsLeft'}),
                semanticLabel: mo.consentDecline,
                variant: NdButtonVariant.secondary,
                size: NdButtonSize.large,
                expand: true,
                onPressed: onDecline,
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
