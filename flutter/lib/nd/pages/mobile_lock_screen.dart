import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';

/// The phone app's lock: covers everything until the person confirms with a
/// fingerprint, face or the phone PIN.
class NdMobileLockView extends StatelessWidget {
  const NdMobileLockView({super.key, required this.onUnlock, this.busy = false});

  final VoidCallback onUnlock;
  final bool busy;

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
                child: Icon(Icons.lock_outline_rounded, size: 30, color: c.brand),
              ),
            ),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text(mo.lockTitle,
                  textAlign: TextAlign.center,
                  style: NdText.title.copyWith(fontSize: 24, height: 32 / 24, color: c.ink)),
            ),
            const SizedBox(height: 8),
            Text(mo.lockText, textAlign: TextAlign.center, style: NdText.body.copyWith(color: c.muted)),
            const Spacer(),
            NdButton(
              label: mo.lockButton,
              icon: Icons.fingerprint_rounded,
              size: NdButtonSize.large,
              expand: true,
              onPressed: busy ? null : onUnlock,
            ),
          ]),
        ),
      ),
    );
  }
}
