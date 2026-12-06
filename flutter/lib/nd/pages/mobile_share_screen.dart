import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'mobile_shell.dart';

/// One Android permission the phone needs to be helped: granted, or a button
/// that opens the system screen for it.
class NdAndroidPerm {
  const NdAndroidPerm({
    required this.icon,
    required this.title,
    required this.why,
    required this.granted,
    this.onFix,
    this.fixLabel,
  });

  final IconData icon;
  final String title;
  final String why;
  final bool granted;
  final VoidCallback? onFix;
  final String? fixLabel;
}

/// "My screen" on the phone: access off or waiting, ID and one-time
/// password, Android permissions, and the scam warning.
class NdMobileShareView extends StatelessWidget {
  const NdMobileShareView({
    super.key,
    required this.on,
    required this.id,
    required this.onTurnOn,
    required this.onTurnOff,
    required this.perms,
    this.password,
    this.onNewPassword,
    this.busy = false,
    this.onShowRequest,
    this.org,
    this.menu,
  });

  final bool on;
  final String id;

  /// Null when the phone takes no one-time password (approval only).
  final String? password;
  final VoidCallback? onNewPassword;
  final VoidCallback? onTurnOn;

  /// Null when the build hides "stop".
  final VoidCallback? onTurnOff;
  final List<NdAndroidPerm> perms;

  /// Switching on or off is in progress.
  final bool busy;

  /// A request is waiting and its screen was put away.
  final VoidCallback? onShowRequest;
  final String? org;

  /// Upstream's options menu, until Settings takes it over.
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final mo = NdL.mo;
    final s = NdL.s;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: NdMobileTopBar(org: org)),
        if (menu != null) Padding(padding: const EdgeInsets.only(right: 4), child: menu),
      ]),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
          Semantics(
            header: true,
            child: Text(mo.shareTitle, style: NdText.title.copyWith(fontSize: 24, height: 32 / 24, color: c.ink)),
          ),
          const SizedBox(height: 12),
          if (onShowRequest != null) ...[
            _RequestBanner(onTap: onShowRequest!),
            const SizedBox(height: 12),
          ],
          AnimatedSwitcher(
            duration: NdMotion.enterDuration,
            switchInCurve: NdMotion.enter,
            switchOutCurve: NdMotion.enter,
            transitionBuilder: (child, a) => FadeTransition(opacity: a, child: child),
            child: on ? _onCard(context, c, mo, s) : _offCard(context, c, mo),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(mo.sharePerms, style: NdText.heading.copyWith(color: c.ink)),
          ),
          const SizedBox(height: 10),
          NdMobileCard(
            child: Column(children: [
              for (var i = 0; i < perms.length; i++)
                _PermRow(perm: perms[i], last: i == perms.length - 1),
            ]),
          ),
          const SizedBox(height: 16),
          _Aside(text: mo.shareScam),
        ]),
      ),
    ]);
  }

  Widget _offCard(BuildContext context, NdColors c, NdMobileStrings mo) {
    return NdMobileCard(
      key: const ValueKey('off'),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.muted, width: 2)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(mo.shareOff, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
          ),
        ]),
        const SizedBox(height: 8),
        Text(mo.shareOffHint, style: NdText.caption.copyWith(color: c.muted)),
        const SizedBox(height: 16),
        NdButton(
          label: mo.shareTurnOn,
          icon: Icons.power_settings_new_rounded,
          size: NdButtonSize.large,
          expand: true,
          onPressed: busy ? null : onTurnOn,
        ),
      ]),
    );
  }

  Widget _onCard(BuildContext context, NdColors c, NdMobileStrings mo, NdStrings s) {
    return NdMobileCard(
      key: const ValueKey('on'),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const NdStatusDot(NdStatus.online),
          const SizedBox(width: 10),
          Expanded(
            child: Text(mo.shareWaiting, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
          ),
        ]),
        const SizedBox(height: 16),
        NdIdDisplay(id: id, label: mo.shareYourId, copyLabel: s.copyId, copiedLabel: s.copied),
        if (password != null) ...[
          const SizedBox(height: 16),
          NdPasswordDisplay(
            password: password!,
            label: mo.sharePassword,
            showLabel: s.show,
            hideLabel: s.hide,
            refreshLabel: mo.shareNewPassword,
            onRefresh: onNewPassword,
          ),
        ],
        const SizedBox(height: 12),
        Text(password != null ? mo.shareHint : mo.shareHintNoPassword,
            style: NdText.caption.copyWith(color: c.muted)),
        if (onTurnOff != null) ...[
          const SizedBox(height: 16),
          NdButton(
            label: mo.shareTurnOff,
            variant: NdButtonVariant.secondary,
            expand: true,
            onPressed: busy ? null : onTurnOff,
          ),
        ],
      ]),
    );
  }
}

class _RequestBanner extends StatelessWidget {
  const _RequestBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: c.signal.withAlpha(0x33),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.signal),
      ),
      child: Row(children: [
        Icon(Icons.notifications_active_outlined, size: 22, color: c.ink),
        const SizedBox(width: 10),
        Expanded(
          child: Text(NdL.mo.consentTitle, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 8),
        NdButton(label: NdL.mo.shareShowRequest, size: NdButtonSize.small, onPressed: onTap),
      ]),
    );
  }
}

class _PermRow extends StatelessWidget {
  const _PermRow({required this.perm, required this.last});
  final NdAndroidPerm perm;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: c.lineSoft))),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(perm.icon, size: 22, color: perm.granted ? c.brand : c.muted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(perm.title, style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(perm.why, style: NdText.caption.copyWith(color: c.muted)),
            if (!perm.granted && perm.onFix != null) ...[
              const SizedBox(height: 8),
              NdButton(
                label: perm.fixLabel ?? NdL.mo.permOpen,
                variant: NdButtonVariant.secondary,
                size: NdButtonSize.small,
                onPressed: perm.onFix,
              ),
            ],
          ]),
        ),
        if (perm.granted) ...[
          const SizedBox(width: 8),
          Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.check_rounded, size: 18, color: c.brand),
            const SizedBox(width: 4),
            Text(NdL.mo.permOk, style: NdText.caption.copyWith(color: c.brand, fontWeight: FontWeight.w600)),
          ]),
        ],
      ]),
    );
  }
}

/// The quiet warning under a screen: a shield and plain words.
class _Aside extends StatelessWidget {
  const _Aside({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.shield_outlined, size: 20, color: c.muted),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: NdText.caption.copyWith(color: c.ink))),
      ]),
    );
  }
}

/// Exposed for the other client screens.
class NdMobileAside extends StatelessWidget {
  const NdMobileAside(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => _Aside(text: text);
}
