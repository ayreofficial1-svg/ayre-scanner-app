import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/authentication/services/auth_validators.dart';
import 'package:ayre_scanner/features/authentication/widgets/auth_widgets.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_masthead.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Sends a password-reset email. The confirmation is the same whether or not
/// an account exists for the address.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const int _cooldownSeconds = 60;

  late final TextEditingController _email;
  Timer? _timer;
  bool _loading = false;
  bool _submitted = false;
  bool _sent = false;
  final _cooldown = ValueNotifier(0);
  final _emailFocus = FocusNode();
  AuthFailure? _error;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.initialEmail.trim());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cooldown.dispose();
    _emailFocus.dispose();
    _email.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    _cooldown.value = _cooldownSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _cooldown.value = (_cooldownSeconds - timer.tick).clamp(0, _cooldownSeconds);
      if (_cooldown.value == 0) timer.cancel();
    });
  }

  Future<void> _send() async {
    if (_loading || _cooldown.value > 0) return;
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (AuthValidators.email(_email.text) != null) {
      focusInvalidField(_emailFocus);
      return;
    }
    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _sent = false;
    });
    try {
      await AuthService.instance.sendPasswordReset(_email.text);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _sent = true;
      });
      AppHaptics.success(context);
      _startCooldown();
    } on AuthFailure catch (e) {
      if (!mounted) return;
      AppHaptics.error(context);
      setState(() {
        _loading = false;
        _error = e;
      });
      if (e.kind == AuthFailureKind.invalidEmail) {
        focusInvalidField(_emailFocus);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final emailError = _error?.kind == AuthFailureKind.invalidEmail
        ? _error?.message
        : _submitted
        ? AuthValidators.email(_email.text)
        : null;

    return AuthScaffold(
      showBack: true,
      title: 'Forgot password',
      subtitle: _sent ? null : 'Enter your email to request a reset link.',
      tone: AyreMastTone.standard,
      children: [
        AuthField(
          label: 'Email',
          controller: _email,
          focusNode: _emailFocus,
          hint: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.done,
          errorText: emailError,
          enabled: !_loading,
          onChanged: _submitted
              ? (_) => setState(() {
                  _sent = false;
                  _error = null;
                })
              : null,
          onSubmitted: (_) => _send(),
        ),
        if (_sent) ...[
          const SizedBox(height: AppSpace.s13),
          AuthMessage(
            glyph: AyreGlyph.check,
            message:
                'Email sent if an account exists for ${_email.text.trim()}. '
                'Check your inbox and spam folder for the reset link.',
          ),
        ],
        if (_error != null && emailError == null) ...[
          const SizedBox(height: AppSpace.s13),
          AuthMessage(message: _error!.message),
        ],
        const SizedBox(height: AppSpace.s21),
        ValueListenableBuilder(
          valueListenable: _cooldown,
          builder: (_, seconds, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AyreButton(
                label: _sent ? 'Resend link' : 'Send reset link',
                busy: _loading,
                onPressed: seconds == 0 ? _send : null,
              ),
              if (!_loading) ResendStatus(seconds: seconds),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s13),
        AyreButton(
          label: 'Back to sign in',
          kind: AyreButtonKind.outline,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}
