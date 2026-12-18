import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';

enum NdSignInStep { credentials, code }

/// How the second step reaches the technician.
enum NdCodeKind { authenticator, email }

/// Company sign-in for technicians: login and password, then a six-digit
/// code. Work accounts (OIDC) come in [sso]; the client builds those buttons
/// because each one runs its own browser flow.
class NdSignInView extends StatelessWidget {
  const NdSignInView({
    super.key,
    required this.step,
    required this.onSkip,
    this.login,
    this.password,
    this.onSubmit,
    this.code,
    this.onConfirm,
    this.onOtherAccount,
    this.loginError,
    this.passwordError,
    this.busy = false,
    this.showPasswordLogin = true,
    this.sso,
    this.ssoLoading = false,
    this.ssoError,
    this.onRetrySso,
    this.codeKind = NdCodeKind.authenticator,
    this.email,
    this.codeError,
    this.loginFocus,
  });

  final NdSignInStep step;
  final TextEditingController? login;
  final TextEditingController? password;
  final VoidCallback? onSubmit;
  final String? loginError;
  final String? passwordError;
  final bool busy;

  /// False when the build allows only work accounts.
  final bool showPasswordLogin;

  /// Work-account buttons; null or empty hides the block.
  final Widget? sso;
  final bool ssoLoading;
  final String? ssoError;
  final VoidCallback? onRetrySso;

  final TextEditingController? code;
  final NdCodeKind codeKind;
  final String? email;
  final String? codeError;

  /// Called with the code (digits only for the authenticator).
  final ValueChanged<String>? onConfirm;
  final VoidCallback? onOtherAccount;
  final VoidCallback onSkip;
  final FocusNode? loginFocus;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= 860;
      final card = _card(context);
      final pad = wide ? 40.0 : 24.0;
      final content = wide
          ? Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: 420, child: card),
                const SizedBox(width: 48),
                const SizedBox(width: 300, child: NdSignInBenefits()),
              ],
            )
          : ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: card);
      // A short window (or the Microsoft/Google waiting step) must scroll, not clip.
      return ColoredBox(
        color: c.surface,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(pad),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: box.hasBoundedWidth ? box.maxWidth - pad * 2 : 0,
              minHeight: box.hasBoundedHeight ? box.maxHeight - pad * 2 : 0,
            ),
            child: Center(child: content),
          ),
        ),
      );
    });
  }

  Widget _card(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    return Container(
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
            const NdLogo(size: 32),
            const SizedBox(width: 10),
            Text('Neo Desk', style: NdText.heading.copyWith(color: c.ink)),
          ]),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: NdMotion.enterDuration,
            switchInCurve: NdMotion.enter,
            switchOutCurve: NdMotion.enter,
            child: KeyedSubtree(
              key: ValueKey(step),
              child: step == NdSignInStep.credentials
                  ? _credentials(context)
                  : _code(context),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                Text(m.signInOnlyConnect, style: NdText.caption.copyWith(color: c.muted)),
                _Link(label: m.signInSkip, onTap: onSkip),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading(BuildContext context, String title, String subtitle) {
    final c = NdColors.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(header: true, child: Text(title, style: NdText.title.copyWith(color: c.ink))),
      const SizedBox(height: 4),
      Text(subtitle, style: NdText.body.copyWith(color: c.muted)),
    ]);
  }

  Widget _credentials(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    final hasSso = sso != null || ssoLoading || ssoError != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _heading(context, m.signInTitle, m.signInSubtitle),
      const SizedBox(height: 16),
      if (showPasswordLogin && login != null && password != null) ...[
        NdField(
          label: m.signInLogin,
          controller: login!,
          focusNode: loginFocus,
          error: loginError,
          enabled: !busy,
          autofillHints: const [AutofillHints.username, AutofillHints.email],
          keyboardType: TextInputType.emailAddress,
          onSubmitted: (_) => onSubmit?.call(),
        ),
        const SizedBox(height: 16),
        NdField(
          label: m.signInPassword,
          controller: password!,
          error: passwordError,
          enabled: !busy,
          obscure: true,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => onSubmit?.call(),
        ),
        const SizedBox(height: 16),
        NdButton(
          label: m.signIn,
          size: NdButtonSize.large,
          expand: true,
          onPressed: busy ? null : onSubmit,
        ),
        if (busy) ...[
          const SizedBox(height: 8),
          LinearProgressIndicator(minHeight: 2, color: c.brand, backgroundColor: c.lineSoft),
        ],
      ],
      if (hasSso) ...[
        if (showPasswordLogin) ...[
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: Divider(color: c.line, height: 1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(m.signInOrSso, style: NdText.caption.copyWith(color: c.muted)),
            ),
            Expanded(child: Divider(color: c.line, height: 1)),
          ]),
          const SizedBox(height: 16),
        ],
        if (ssoLoading)
          LinearProgressIndicator(minHeight: 2, color: c.brand, backgroundColor: c.lineSoft)
        else if (ssoError != null)
          NdErrorBanner(
            text: ssoError!,
            action: onRetrySso == null
                ? null
                : NdButton(
                    label: m.retry,
                    variant: NdButtonVariant.ghost,
                    size: NdButtonSize.small,
                    onPressed: onRetrySso,
                  ),
          )
        else if (sso != null)
          sso!,
      ],
    ]);
  }

  Widget _code(BuildContext context) {
    final m = NdL.m;
    final code = this.code ?? TextEditingController();
    final digitsOnly = codeKind == NdCodeKind.authenticator;
    final hint = codeKind == NdCodeKind.authenticator
        ? m.signInTfaHint
        : (email == null || email!.isEmpty
            ? m.signInEmailHintNoAddress
            : NdStrings.fill(m.signInEmailHint, {'email': email!}));
    String raw(String v) => v.replaceAll(' ', '');
    bool ready(String v) {
      final r = raw(v);
      return r.length == 6 && (!digitsOnly || RegExp(r'^\d{6}$').hasMatch(r));
    }

    void confirm() {
      if (ready(code.text) && !busy) onConfirm?.call(raw(code.text));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _heading(context, m.signInCodeTitle, hint),
      const SizedBox(height: 16),
      NdField(
        label: digitsOnly ? m.signInSixDigits : m.signInCodeField,
        controller: code,
        error: codeError,
        enabled: !busy,
        autofocus: true,
        mono: true,
        hint: digitsOnly ? '000 000' : null,
        autofillHints: const [AutofillHints.oneTimeCode],
        keyboardType: digitsOnly ? TextInputType.number : TextInputType.text,
        inputFormatters: digitsOnly
            ? [FilteringTextInputFormatter.digitsOnly, const _CodeFormatter()]
            : [LengthLimitingTextInputFormatter(6)],
        onSubmitted: (_) => confirm(),
      ),
      const SizedBox(height: 16),
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: code,
        builder: (context, v, _) => NdButton(
          label: m.signInConfirm,
          size: NdButtonSize.large,
          expand: true,
          onPressed: ready(v.text) && !busy ? confirm : null,
        ),
      ),
      if (busy) ...[
        const SizedBox(height: 8),
        LinearProgressIndicator(
          minHeight: 2,
          color: NdColors.of(context).brand,
          backgroundColor: NdColors.of(context).lineSoft,
        ),
      ],
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: NdButton(
          label: m.signInOtherAccount,
          variant: NdButtonVariant.ghost,
          size: NdButtonSize.small,
          onPressed: busy ? null : onOtherAccount,
        ),
      ),
    ]);
  }
}

/// "With a company account": why sign in at all.
class NdSignInBenefits extends StatelessWidget {
  const NdSignInBenefits({super.key});

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    final items = [
      (Icons.menu_book_outlined, m.signInBenefit1),
      (Icons.desktop_windows_outlined, m.signInBenefit2),
      (Icons.verified_user_outlined, m.signInBenefit3),
      (Icons.schedule, m.signInBenefit4),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(m.signInBenefitsHeader, style: NdText.heading.copyWith(color: c.ink)),
        ),
        const SizedBox(height: 18),
        for (final (icon, text) in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, size: 22, color: c.brand),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: NdText.body.copyWith(color: c.ink))),
            ]),
          ),
      ],
    );
  }
}

/// Labelled text field: 13/18 600 label above, 44 px field, error below.
class NdField extends StatelessWidget {
  const NdField({
    super.key,
    required this.label,
    required this.controller,
    this.error,
    this.hint,
    this.enabled = true,
    this.obscure = false,
    this.mono = false,
    this.autofocus = false,
    this.focusNode,
    this.keyboardType,
    this.autofillHints,
    this.inputFormatters,
    this.onSubmitted,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? error;
  final String? hint;
  final bool enabled;
  final bool obscure;
  final bool mono;
  final bool autofocus;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final style = mono
        ? NdText.deviceId.copyWith(fontSize: 22, height: 1.2, color: c.ink)
        : NdText.body.copyWith(color: c.ink);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(label, style: NdText.caption.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        obscureText: obscure,
        autofocus: autofocus,
        keyboardType: keyboardType,
        autofillHints: autofillHints,
        inputFormatters: inputFormatters,
        onSubmitted: onSubmitted,
        onChanged: onChanged,
        style: style,
        cursorColor: c.brand,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: c.surfaceRaised,
          hintText: hint,
          hintStyle: style.copyWith(color: c.muted),
          errorText: error,
          errorMaxLines: 3,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: mono ? 12 : 12),
          border: _border(c.line),
          enabledBorder: _border(c.line),
          disabledBorder: _border(c.lineSoft),
          focusedBorder: _border(c.brand, 1.5),
          errorBorder: _border(c.danger),
          focusedErrorBorder: _border(c.danger, 1.5),
        ),
      ),
    ]);
  }

  static OutlineInputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color, width: width),
      );
}

class _Link extends StatelessWidget {
  const _Link({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return NdPressable(
      onTap: onTap,
      semanticLabel: label,
      scale: false,
      builder: (context, states) {
        final hovered = states.contains(WidgetState.hovered);
        return ndWithFocusRing(
          focused: states.contains(WidgetState.focused),
          c: c,
          radius: 4,
          child: Text(
            label,
            style: NdText.caption.copyWith(
              color: hovered ? c.brandHover : c.brand,
              decoration: TextDecoration.underline,
              decorationColor: hovered ? c.brandHover : c.brand,
            ),
          ),
        );
      },
    );
  }
}

/// Groups the six digits as `123 456`.
class _CodeFormatter extends TextInputFormatter {
  const _CodeFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var d = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 6) d = d.substring(0, 6);
    final text = d.length > 3 ? '${d.substring(0, 3)} ${d.substring(3)}' : d;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

/// One work-account button ("Войти через Microsoft"): outlined like a
/// secondary button, the provider's mark on the left, full width.
class NdSsoButton extends StatelessWidget {
  const NdSsoButton({
    super.key,
    required this.provider,
    required this.mark,
    required this.onPressed,
    this.busy = false,
  });

  final String provider;
  final Widget mark;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final label = NdStrings.fill(NdL.m.signInWith, {'provider': provider});
    return SizedBox(
      height: 40,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          backgroundColor: c.surface,
          disabledForegroundColor: c.muted,
          side: BorderSide(color: c.line),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: NdText.body.copyWith(fontWeight: FontWeight.w500),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          SizedBox(
            width: 20,
            height: 20,
            child: busy
                ? Padding(
                    padding: const EdgeInsets.all(2),
                    child: CircularProgressIndicator(strokeWidth: 2, color: c.brand),
                  )
                : mark,
          ),
          const SizedBox(width: 10),
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

/// Under a work-account button while its sign-in runs in the browser, or
/// after it failed.
class NdSsoStatus extends StatelessWidget {
  const NdSsoStatus({super.key, this.waiting = false, this.url = '', this.onCopy, this.error});

  final bool waiting;
  final String url;
  final VoidCallback? onCopy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final m = NdL.m;
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.error_outline, size: 16, color: c.danger),
          ),
          const SizedBox(width: 6),
          Expanded(child: Text(error!, style: NdText.caption.copyWith(color: c.danger))),
        ]),
      );
    }
    if (!waiting) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(m.signInSsoWaiting, style: NdText.caption.copyWith(color: c.ink)),
        if (url.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(m.signInBrowserHint, style: NdText.caption.copyWith(color: c.muted)),
          const SizedBox(height: 6),
          NdButton(
            label: m.signInCopyLink,
            icon: Icons.content_copy_rounded,
            variant: NdButtonVariant.secondary,
            size: NdButtonSize.small,
            onPressed: onCopy,
          ),
        ],
      ]),
    );
  }
}
