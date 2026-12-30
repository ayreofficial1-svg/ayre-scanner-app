import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/authentication/services/auth_validators.dart';
import 'package:ayre_scanner/features/authentication/widgets/auth_widgets.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_masthead.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Email + password sign in. Success needs no navigation: the startup gate
/// listens to the auth state and swaps to the app.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.onCreateAccount, this.restoring = false});

  final bool restoring;

  /// Switch root forms when the user chose Sign in in the introduction.
  final VoidCallback? onCreateAccount;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _submitted = false;
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  AuthFailure? _error;

  @override
  void dispose() {
    _emailFocus.dispose();
    _email.dispose();
    _passwordFocus.dispose();
    _password.dispose();
    super.dispose();
  }

  // Until validation starts, the text fields handle edits on their own.
  void _onEdited(String _) => setState(() => _error = null);

  Future<void> _signIn() async {
    if (_loading) return;
    AuthService.instance.clearNotice();
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (AuthValidators.email(_email.text) != null) {
      focusInvalidField(_emailFocus);
      return;
    }
    if (_password.text.isEmpty) {
      focusInvalidField(_passwordFocus);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await AuthService.instance.signIn(
        email: _email.text,
        password: _password.text,
      );
      TextInput.finishAutofillContext();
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

  void _open(Widget screen) {
    AuthService.instance.clearNotice();
    Navigator.of(context).push(terminalRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final emailError = _error?.kind == AuthFailureKind.invalidEmail
        ? _error?.message
        : _submitted
        ? AuthValidators.email(_email.text)
        : null;
    final passError = _submitted && _password.text.isEmpty
        ? 'Enter your password'
        : null;

    return AuthScaffold(
      title: 'Sign in',
      subtitle: !widget.restoring && MediaQuery.sizeOf(context).height >= 800
          ? 'Welcome back.'
          : null,
      tone: AyreMastTone.standard,
      children: [
        if (widget.restoring) ...[
          AyreCard(
            color: context.tokens.accentSoft,
            padding: const EdgeInsets.all(AppSpace.s13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AyreIcon(AyreGlyph.refresh, color: context.tokens.accentInk),
                    const SizedBox(width: AppSpace.s8),
                    Expanded(
                      child: Text(
                        'Restore purchases',
                        style: AppTypo.sectionHeading(context.tokens),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  'Sign in to your existing account to restore purchases.',
                  style: AppTypo.body(context.tokens),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s13),
        ],
        ValueListenableBuilder<String?>(
          valueListenable: AuthService.instance.notice,
          builder: (context, notice, _) => notice == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.s13),
                  child: AuthMessage(message: notice, notice: true),
                ),
        ),
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthField(
                label: 'Email',
                controller: _email,
                focusNode: _emailFocus,
                hint: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                errorText: emailError,
                enabled: !_loading,
                onChanged: _submitted ? _onEdited : null,
              ),
              const SizedBox(height: AppSpace.s13),
              AuthField(
                label: 'Password',
                controller: _password,
                focusNode: _passwordFocus,
                hint: 'Your password',
                password: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                errorText: passError,
                enabled: !_loading,
                onChanged: _submitted ? _onEdited : null,
                onSubmitted: (_) => _signIn(),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: AuthTextLink(
            label: 'Forgot password?',
            onTap: _loading
                ? null
                : () => _open(ForgotPasswordScreen(initialEmail: _email.text)),
          ),
        ),
        if (_error != null && emailError == null) ...[
          const SizedBox(height: AppSpace.xs),
          AuthMessage(message: _error!.message),
          const SizedBox(height: AppSpace.s13),
        ] else
          const SizedBox(height: AppSpace.s8),
        AyreButton(
          label: 'Sign in',
          busy: _loading,
          onPressed: _loading ? null : _signIn,
        ),
        const SizedBox(height: AppSpace.s13),
        AyreButton(
          label: 'Create account',
          kind: AyreButtonKind.outline,
          onPressed: _loading
              ? null
              : () {
                  final create = widget.onCreateAccount;
                  if (create == null) {
                    _open(const RegisterScreen());
                  } else {
                    AuthService.instance.clearNotice();
                    create();
                  }
                },
        ),
      ],
    );
  }
}
