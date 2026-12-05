import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';

/// The IT company behind this build, when the build names one.
class NdOrgInfo {
  const NdOrgInfo({required this.name, this.legalName, this.verified = false, this.contacts});

  /// Short name used in sentences: "ТехСервис".
  final String name;

  /// Name on the card: "ООО «ТехСервис»"; falls back to [name].
  final String? legalName;
  final bool verified;

  /// Phone and email in one line.
  final String? contacts;
}

/// First run on the client's computer: who looks after it, how Neo Desk will
/// be installed, and the number to give the technician.
class NdFirstRunView extends StatelessWidget {
  const NdFirstRunView({
    super.key,
    required this.step,
    required this.onNext,
    required this.onBack,
    this.org,
    this.startMenu = true,
    this.onStartMenu,
    this.desktopIcon = true,
    this.onDesktopIcon,
    this.printer = false,
    this.onPrinter,
    this.installPath = '',
    this.onChangePath,
    this.pathNote,
    this.installing = false,
    this.onInstall,
    this.onRunWithout,
    this.onAgreement,
    this.myId = '',
    this.onClose,
  });

  /// 1, 2 or 3.
  final int step;
  final NdOrgInfo? org;
  final VoidCallback onNext;
  final VoidCallback onBack;

  final bool startMenu;
  final ValueChanged<bool>? onStartMenu;
  final bool desktopIcon;
  final ValueChanged<bool>? onDesktopIcon;
  final bool printer;

  /// Null hides the printer option.
  final ValueChanged<bool>? onPrinter;
  final String installPath;
  final VoidCallback? onChangePath;

  /// Upstream's warning about the chosen folder, if any.
  final Widget? pathNote;
  final bool installing;
  final VoidCallback? onInstall;
  final VoidCallback? onRunWithout;
  final VoidCallback? onAgreement;

  final String myId;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      color: c.surface,
      alignment: Alignment.center,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: c.surfaceRaised,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  const NdLogo(size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                            org?.name ?? 'Neo Desk',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NdText.heading.copyWith(fontSize: 16, color: c.ink),
                          ),
                  ),
                  const SizedBox(width: 12),
                  NdStepDots(step: step),
                ]),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: NdMotion.enterDuration,
                  switchInCurve: NdMotion.enter,
                  switchOutCurve: NdMotion.enter,
                  child: KeyedSubtree(
                    key: ValueKey(step),
                    child: switch (step) {
                      1 => _about(context),
                      2 => _install(context),
                      _ => NdFirstRunDone(org: org, myId: myId, onClose: onClose),
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _about(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    final o = org;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _title(context, o == null ? m.firstWelcome : NdStrings.fill(m.firstServedBy, {'org': o.name})),
      const SizedBox(height: 18),
      Text(o == null ? m.firstWelcomeText : m.firstInstalledBy, style: NdText.body.copyWith(color: c.muted)),
      if (o != null) ...[
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: c.line),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(o.legalName ?? o.name,
                    style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                if (o.verified)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: c.brandTint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.verified_user_outlined, size: 14, color: c.brand),
                      const SizedBox(width: 6),
                      Text(m.firstVerified, style: NdText.label.copyWith(color: c.brand)),
                    ]),
                  ),
              ],
            ),
            if ((o.contacts ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              SelectableText(
                NdStrings.fill(m.firstSupport, {'contacts': o.contacts!}),
                style: NdText.caption.copyWith(fontSize: 14, color: c.muted),
              ),
            ],
          ]),
        ),
      ],
      const SizedBox(height: 18),
      for (final r in [m.firstRule1, m.firstRule2, m.firstRule3])
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, right: 10, left: 4),
              child: Container(width: 5, height: 5, decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle)),
            ),
            Expanded(child: Text(r, style: NdText.body.copyWith(color: c.ink))),
          ]),
        ),
      const SizedBox(height: 12),
      Align(
        alignment: Alignment.centerRight,
        child: NdButton(label: m.firstGotIt, onPressed: onNext),
      ),
    ]);
  }

  Widget _install(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    final enabled = !installing;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _title(context, m.firstHowItWorks),
      const SizedBox(height: 18),
      Text(m.firstServiceNote, style: NdText.body.copyWith(color: c.muted)),
      const SizedBox(height: 18),
      NdCheckRow(
        label: m.firstStartMenu,
        value: startMenu,
        onChanged: enabled ? onStartMenu : null,
      ),
      const SizedBox(height: 12),
      NdCheckRow(
        label: m.firstDesktopIcon,
        value: desktopIcon,
        onChanged: enabled ? onDesktopIcon : null,
      ),
      if (onPrinter != null) ...[
        const SizedBox(height: 12),
        NdCheckRow(
          label: m.firstPrinter,
          hint: m.firstPrinterHint,
          value: printer,
          onChanged: enabled ? onPrinter : null,
        ),
      ],
      const SizedBox(height: 18),
      NdLabel(m.firstPath),
      const SizedBox(height: 6),
      Row(children: [
        Expanded(
          child: Container(
            height: 40,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: c.line),
            ),
            child: Text(
              installPath,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NdText.data.copyWith(color: c.ink),
            ),
          ),
        ),
        if (onChangePath != null) ...[
          const SizedBox(width: 8),
          NdButton(
            label: m.firstChangePath,
            icon: Icons.folder_outlined,
            variant: NdButtonVariant.secondary,
            onPressed: enabled ? onChangePath : null,
          ),
        ],
      ]),
      if (pathNote != null) ...[const SizedBox(height: 6), pathNote!],
      if (org != null) ...[
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: c.line),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            NdLockedNote(NdStrings.fill(m.firstSetBy, {'org': org!.name})),
            const SizedBox(height: 4),
            Text(
              NdStrings.fill(m.firstNoUnattended, {'org': org!.name}),
              style: NdText.caption.copyWith(fontSize: 14, color: c.ink),
            ),
          ]),
        ),
      ],
      const SizedBox(height: 18),
      Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, children: [
        Text(m.firstAgreement, style: NdText.caption.copyWith(color: c.muted)),
        if (onAgreement != null)
          NdPressable(
            onTap: onAgreement,
            semanticLabel: m.firstAgreementLink,
            scale: false,
            builder: (context, states) => ndWithFocusRing(
              focused: states.contains(WidgetState.focused),
              c: c,
              radius: 4,
              child: Text(
                m.firstAgreementLink,
                style: NdText.caption.copyWith(
                  color: c.brand,
                  decoration: TextDecoration.underline,
                  decorationColor: c.brand,
                ),
              ),
            ),
          )
        else
          Text(m.firstAgreementLink, style: NdText.caption.copyWith(color: c.muted)),
      ]),
      if (installing) ...[
        const SizedBox(height: 12),
        LinearProgressIndicator(minHeight: 2, color: c.brand, backgroundColor: c.lineSoft),
      ],
      const SizedBox(height: 18),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          NdButton(
            label: m.back,
            variant: NdButtonVariant.secondary,
            onPressed: enabled ? onBack : null,
          ),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (onRunWithout != null)
              NdButton(
                label: m.firstRunWithout,
                variant: NdButtonVariant.ghost,
                onPressed: enabled ? onRunWithout : null,
              ),
            NdButton(
              label: installing ? m.firstInstalling : m.firstInstall,
              icon: Icons.shield_outlined,
              onPressed: enabled ? onInstall : null,
            ),
          ]),
        ],
      ),
    ]);
  }
}

Widget _title(BuildContext context, String text) => Semantics(
      header: true,
      child: Text(text, style: NdText.title.copyWith(color: NdColors.of(context).ink)),
    );

/// The last step: the number to tell the technician. Also shown once in
/// the main window after the installed app starts.
class NdFirstRunDone extends StatelessWidget {
  const NdFirstRunDone({super.key, required this.myId, this.org, this.onClose});
  final String myId;
  final NdOrgInfo? org;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _title(context, m.firstAllSet),
      const SizedBox(height: 18),
      Text(
        org == null ? m.firstCallHintGeneric : NdStrings.fill(m.firstCallHint, {'org': org!.name}),
        style: NdText.body.copyWith(color: c.muted),
      ),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(8)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          NdLabel(m.firstComputerNumber),
          const SizedBox(height: 4),
          SelectableText(
            ndFormatId(myId),
            style: NdText.deviceId.copyWith(fontSize: 32, height: 40 / 32, letterSpacing: 1.3, color: c.ink),
          ),
        ]),
      ),
      const SizedBox(height: 18),
      Text(m.firstTrayHint, style: NdText.caption.copyWith(color: c.muted)),
      if (onClose != null) ...[
        const SizedBox(height: 18),
        Align(
          alignment: Alignment.centerRight,
          child: NdButton(label: m.firstClose, onPressed: onClose),
        ),
      ],
    ]);
  }
}

/// Step indicator: the current step is a 24 px pill, done steps are filled.
class NdStepDots extends StatelessWidget {
  const NdStepDots({super.key, required this.step, this.count = 3});
  final int step;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    final names = [m.firstStepAbout, m.firstStepSettings, m.firstStepReady];
    return Semantics(
      label: '${m.firstSteps}: ${NdStrings.fill(m.firstStep, {'n': '$step', 'name': names[(step - 1).clamp(0, 2)]})}',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 1; i <= count; i++) ...[
          if (i > 1) const SizedBox(width: 6),
          AnimatedContainer(
            duration: NdMotion.enterDuration,
            curve: NdMotion.enter,
            width: i == step ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i <= step ? c.brand : c.line,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ]),
    );
  }
}

/// Checkbox with a label and an optional hint underneath; the whole row
/// toggles.
class NdCheckRow extends StatelessWidget {
  const NdCheckRow({super.key, required this.label, required this.value, this.onChanged, this.hint});
  final String label;
  final String? hint;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final enabled = onChanged != null;
    return MergeSemantics(
      child: NdPressable(
        onTap: enabled ? () => onChanged!(!value) : null,
        scale: false,
        builder: (context, states) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 20,
            height: 22,
            child: Checkbox(
              value: value,
              onChanged: enabled ? (v) => onChanged!(v ?? false) : null,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
              activeColor: c.brand,
              checkColor: c.onBrand,
              side: BorderSide(color: c.muted, width: 1.5),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: NdText.body.copyWith(color: enabled ? c.ink : c.muted)),
              if (hint != null) Text(hint!, style: NdText.caption.copyWith(color: c.muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// The raised card the first-run steps sit on.
class NdFirstRunCard extends StatelessWidget {
  const NdFirstRunCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line),
      ),
      child: child,
    );
  }
}
