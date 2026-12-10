import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../l10n.dart';
import '../pages/first_run_screen.dart';
import 'live_common.dart';
import 'settings_live.dart' show ndPrivacyUrl;

const _kFirstRunShown = 'nd-first-run-shown';

/// The IT company this build was made for, from the build's own options.
/// Empty until MSP builds carry them; the screens then speak for Neo Desk.
NdOrgInfo? ndBuildOrg() {
  String opt(String k) {
    try {
      return bind.mainGetBuildinOption(key: k).trim();
    } catch (_) {
      return '';
    }
  }

  final name = opt('nd-org-name');
  if (name.isEmpty) return null;
  final legal = opt('nd-org-legal-name');
  final contacts = opt('nd-org-contacts');
  return NdOrgInfo(
    name: name,
    legalName: legal.isEmpty ? null : legal,
    verified: opt('nd-org-verified') == 'Y',
    contacts: contacts.isEmpty ? null : contacts,
  );
}

/// The note beside a setting the build fixes: "Задано ТехСервис" in an MSP
/// build, "Задано в сборке" otherwise.
String ndLockedText() {
  final org = ndBuildOrg();
  return org == null ? NdL.mo.setLocked : NdStrings.fill(NdL.m.firstSetBy, {'org': org.name});
}

/// The note above the server fields, naming the MSP when the build has one.
String ndServersLockedText() {
  final org = ndBuildOrg();
  return org == null ? NdL.s.serversLocked : NdStrings.fill(NdL.m.serversLockedBy, {'org': org.name});
}

/// Steps 1 and 2 of the first run in upstream's install window. The install
/// itself (options, folder check, elevation) stays in install_page.dart;
/// this widget only shows its state.
class NdFirstRunLive extends StatefulWidget {
  const NdFirstRunLive({
    super.key,
    required this.startMenu,
    required this.desktopIcon,
    required this.printer,
    required this.enabled,
    required this.installing,
    required this.path,
    required this.onChangePath,
    required this.onInstall,
    this.onRunWithout,
    this.pathNote,
  });

  final RxBool startMenu;
  final RxBool desktopIcon;
  final RxBool printer;
  final RxBool enabled;
  final RxBool installing;
  final TextEditingController path;
  final VoidCallback onChangePath;
  final VoidCallback onInstall;
  final VoidCallback? onRunWithout;
  final Widget? pathNote;

  @override
  State<NdFirstRunLive> createState() => _NdFirstRunLiveState();
}

class _NdFirstRunLiveState extends State<NdFirstRunLive> {
  int _step = 1;
  final NdOrgInfo? _org = ndBuildOrg();

  @override
  void initState() {
    super.initState();
    ndInitLocale();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.path,
      builder: (context, path, _) => Obx(() {
        final enabled = widget.enabled.value;
        final installing = widget.installing.value;
        void toggle(RxBool o, bool v) {
          if (enabled) o.value = v;
        }

        return NdFirstRunView(
          step: _step,
          org: _org,
          onNext: () => setState(() => _step = 2),
          onBack: () => setState(() => _step = 1),
          startMenu: widget.startMenu.value,
          onStartMenu: (v) => toggle(widget.startMenu, v),
          desktopIcon: widget.desktopIcon.value,
          onDesktopIcon: (v) => toggle(widget.desktopIcon, v),
          printer: widget.printer.value,
          onPrinter: Platform.isWindows ? (v) => toggle(widget.printer, v) : null,
          installPath: path.text,
          onChangePath: enabled ? widget.onChangePath : null,
          pathNote: widget.pathNote,
          installing: installing || !enabled,
          onInstall: enabled ? widget.onInstall : null,
          onRunWithout: widget.onRunWithout,
          onAgreement: () => launchUrlString(ndPrivacyUrl),
        );
      }),
    );
  }
}

/// Step 3, once: the installed app's first start shows the number to give
/// the technician.
Future<void> ndShowFirstRunDoneOnce(BuildContext context) async {
  if (!Platform.isWindows || bind.isOutgoingOnly() || !bind.mainIsInstalled()) return;
  if (bind.mainGetLocalOption(key: _kFirstRunShown) == 'Y') return;
  await bind.mainSetLocalOption(key: _kFirstRunShown, value: 'Y');
  final id = await bind.mainGetMyId();
  if (id.isEmpty || !context.mounted) return;
  final org = ndBuildOrg();
  await showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: NdFirstRunCard(
          child: NdFirstRunDone(
            myId: id,
            org: org,
            onClose: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    ),
  );
}
