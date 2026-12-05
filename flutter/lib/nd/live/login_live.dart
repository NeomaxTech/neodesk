import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart' show CustomAlertDialog;

import '../l10n.dart';
import '../pages/login_screen.dart';
import '../widgets/widgets.dart';
import 'live_common.dart';

/// The sign-in dialog around [NdSignInView]. Upstream's login.dart keeps the
/// whole flow (password, two-factor code, work accounts) and only hands its
/// state here when NdFeatures.screens is on.
Widget ndSignInDialog({
  required NdSignInStep step,
  required VoidCallback onSkip,
  TextEditingController? login,
  TextEditingController? password,
  VoidCallback? onSubmit,
  String? loginError,
  String? passwordError,
  bool busy = false,
  bool showPasswordLogin = true,
  Widget? sso,
  bool ssoLoading = false,
  Object? ssoError,
  VoidCallback? onRetrySso,
  TextEditingController? code,
  NdCodeKind codeKind = NdCodeKind.authenticator,
  String? email,
  String? codeError,
  ValueChanged<String>? onConfirm,
  VoidCallback? onOtherAccount,
  FocusNode? loginFocus,
}) {
  ndInitLocale();
  final m = NdL.m;
  String? ssoText;
  if (ssoError != null) {
    ssoText = showPasswordLogin ? m.signInSsoFailed : m.signInSsoOnlyFailed;
  }
  return Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    insetPadding: const EdgeInsets.all(24),
    child: CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onSkip},
      child: Builder(builder: (context) {
        final c = NdColors.of(context);
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.line),
          ),
          child: SingleChildScrollView(
            child: NdSignInView(
              step: step,
              onSkip: onSkip,
              login: login,
              password: password,
              onSubmit: onSubmit,
              loginError: loginError,
              passwordError: passwordError,
              busy: busy,
              showPasswordLogin: showPasswordLogin,
              sso: sso,
              ssoLoading: ssoLoading,
              ssoError: ssoText,
              onRetrySso: onRetrySso,
              code: code,
              codeKind: codeKind,
              email: email,
              codeError: codeError,
              onConfirm: onConfirm,
              onOtherAccount: onOtherAccount,
              loginFocus: loginFocus,
            ),
          ),
        );
      }),
    ),
  );
}

/// Upstream's dialog manager only takes a CustomAlertDialog; this one draws
/// [child] instead of upstream's frame.
CustomAlertDialog ndAsUpstreamDialog(Widget child) => _NdUpstreamDialog(child: child);

class _NdUpstreamDialog extends CustomAlertDialog {
  const _NdUpstreamDialog({required this.child}) : super(content: const SizedBox.shrink());
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Our message for upstream's "field is empty" errors; server errors pass
/// through as upstream translated them.
String? ndSignInFieldError(String? upstream, TextEditingController field, String ifEmpty) {
  if (upstream == null) return null;
  return field.text.isEmpty ? ifEmpty : upstream;
}
