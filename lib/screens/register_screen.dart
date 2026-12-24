import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/auth_service.dart';
import '../services/auth_validators.dart';
import '../theme/app_theme.dart';
import '../widgets/app_haptics.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_masthead.dart';
import '../widgets/finance_icons.dart';
import 'privacy_policy_screen.dart';
import 'terms_screen.dart';

/// Invokes the callback only after the form passes local validation, immediately
/// before the request. The enclosing flow can then record the selected offer.
typedef SubmitRegistration = Future<void> Function(VoidCallback onValid);

typedef RegistrationActions = Widget Function(
  bool busy,
  SubmitRegistration submit,
);

/// Creates the account. Success needs no navigation: the startup gate listens
/// to the auth state, closes this page and opens the app.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.onSignIn})
    : actions = null,
      preview = false;

  /// Use the same fields, validation, and auth request inside onboarding.
  const RegisterScreen.inline({
    super.key,
    required RegistrationActions this.actions,
    required this.preview,
  }) : onSignIn = null;

  final RegistrationActions? actions;
  final bool preview;

  /// Set when this form is the root destination after the introduction.
  final VoidCallback? onSignIn;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;
  bool _loading = false;
  bool _submitted = false;
  bool _confirmTouched = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _termsTap = TapGestureRecognizer()
      ..onTap = () => Navigator.of(
        context,
      ).push(terminalRoute(builder: (_) => const TermsScreen()));
    _privacyTap = TapGestureRecognizer()
      ..onTap = () => Navigator.of(
        context,
      ).push(terminalRoute(builder: (_) => const PrivacyPolicyScreen()));
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  PasswordCheck get _check => PasswordCheck(_password.text, _email.text);

  FocusNode? get _firstInvalidField {
    if (AuthValidators.name(_name.text) != null) return _nameFocus;
    if (AuthValidators.email(_email.text) != null) return _emailFocus;
    if (!_check.valid) return _passwordFocus;
    if (AuthValidators.confirm(_password.text, _confirm.text) != null) {
      return _confirmFocus;
    }
    return null;
  }

  Future<void> _submit([VoidCallback? onValid]) async {
    if (_loading || widget.preview) return;
    setState(() {
      _submitted = true;
      _error = null;
    });
    final invalid = _firstInvalidField;
    if (invalid != null) {
      if (widget.actions != null) {
        invalid.requestFocus();
      } else {
        FocusScope.of(context).unfocus();
      }
      return;
    }

    FocusScope.of(context).unfocus();
    onValid?.call();
    setState(() => _loading = true);
    try {
      await AuthService.instance.register(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
      TextInput.finishAutofillContext();
    } on AuthFailure catch (e) {
      if (!mounted) return;
      AppHaptics.error(context);
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final confirmError = (_submitted || _confirmTouched)
        ? AuthValidators.confirm(_password.text, _confirm.text)
        : null;
    final matches =
        _confirm.text.isNotEmpty && _confirm.text == _password.text;

    final actions = widget.actions;
    final inline = actions != null;
    final editable = !_loading && !widget.preview;
    final check = _check;
    const passwordHint =
        '${PasswordCheck.minLength}–${PasswordCheck.maxLength} characters '
        'with uppercase, lowercase and a number.';
    final passwordError = !inline
        ? AuthValidators.passwordRequirements
        : !check.notEmail
        ? 'Choose a password different from your email.'
        : 'Use $passwordHint';
    final fields = <Widget>[
      AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthField(
              label: 'Full name',
              floatingLabel: inline,
              controller: _name,
              focusNode: _nameFocus,
              hint: 'Your name',
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              errorText: _submitted ? AuthValidators.name(_name.text) : null,
              enabled: editable,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpace.s13),
            AuthField(
              label: 'Email',
              floatingLabel: inline,
              controller: _email,
              focusNode: _emailFocus,
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              errorText: _submitted
                  ? AuthValidators.email(_email.text)
                  : null,
              enabled: editable,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpace.s13),
            AuthField(
              label: 'Password',
              floatingLabel: inline,
              controller: _password,
              focusNode: _passwordFocus,
              hint: 'Create a password',
              password: true,
              autofillHints: const [AutofillHints.newPassword],
              errorText: _submitted && !check.valid ? passwordError : null,
              enabled: editable,
              onChanged: (_) => setState(() {}),
            ),
            if (!inline) ...[
              const SizedBox(height: AppSpace.s8),
              PasswordChecklist(check: check),
            ] else if (!_submitted && !check.valid) ...[
              const SizedBox(height: AppSpace.xs),
              Text(passwordHint, style: AppTypo.meta(t)),
            ],
            const SizedBox(height: AppSpace.s13),
            AuthField(
              label: 'Confirm password',
              floatingLabel: inline,
              controller: _confirm,
              focusNode: _confirmFocus,
              hint: 'Re-enter your password',
              password: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              errorText: confirmError,
              enabled: editable,
              onChanged: (_) => setState(() => _confirmTouched = true),
              onSubmitted: inline ? null : (_) => _submit(),
            ),
            if (!inline && matches) ...[
              const SizedBox(height: AppSpace.xs),
              Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    FinanceIcon(
                      FinanceGlyph.check,
                      size: 14,
                      color: t.positiveText,
                      strokeWidth: 2,
                    ),
                    const SizedBox(width: AppSpace.xs),
                    Flexible(
                      child: Text(
                        'Passwords match',
                        style: AppTypo.caption(t, color: t.positiveText),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: AppSpace.s13),
        AuthMessage(message: _error!),
      ],
      SizedBox(height: inline ? AppSpace.s13 : AppSpace.s21),
      Text.rich(
        TextSpan(
          style: AppTypo.meta(t),
          children: [
            const TextSpan(text: 'By creating an account you agree to the '),
            TextSpan(
              text: 'Terms',
              recognizer: _termsTap,
              style: AppTypo.meta(
                t,
                color: t.link,
              ).copyWith(
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.w700,
              ),
            ),
            const TextSpan(text: ' and '),
            TextSpan(
              text: 'Privacy policy',
              recognizer: _privacyTap,
              style: AppTypo.meta(
                t,
                color: t.link,
              ).copyWith(
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.w700,
              ),
            ),
            const TextSpan(text: '.'),
          ],
        ),
      ),
      const SizedBox(height: AppSpace.s13),
    ];
    if (actions != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...fields,
          actions(_loading, _submit),
        ],
      );
    }

    return AuthScaffold(
      showBack: widget.onSignIn == null,
      title: 'Create account',
      subtitle: 'Set up your Investee account.',
      tone: AyreMastTone.champagne,
      mastHeight: AppShape.mastRegister,
      bodyTop: AppSpace.s8,
      children: [
        ...fields,
        AyreButton(
          label: 'Create account',
          busy: _loading,
          onPressed: _loading ? null : _submit,
        ),
        const SizedBox(height: AppSpace.s13),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Already have an account?', style: AppTypo.meta(t)),
              AuthTextLink(
                label: 'Sign in',
                onTap: _loading
                    ? null
                    : widget.onSignIn ??
                        () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
