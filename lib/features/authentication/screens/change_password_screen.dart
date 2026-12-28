import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/authentication/services/auth_validators.dart';
import 'package:ayre_scanner/features/authentication/widgets/auth_widgets.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Sets a new password for the signed-in account.
///
/// Reached from Settings → Account. The current password is asked for first,
/// and the new one is typed twice; nothing is sent until both new entries
/// match and meet the same policy as Create account. Pops with `true` once the
/// password has changed, so the caller can confirm it.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _submitted = false;
  bool _confirmTouched = false;
  AuthFailure? _error;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String get _email => AuthService.instance.currentUser?.email ?? '';

  PasswordCheck get _check => PasswordCheck(_password.text, _email);

  String? get _currentError =>
      _current.text.isEmpty ? 'Enter your current password' : null;

  String? get _newError {
    if (_password.text.isNotEmpty && _password.text == _current.text) {
      return 'Choose a password different from your current one';
    }
    if (!_check.valid) return AuthValidators.passwordRequirements;
    return null;
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _error = null;
    });
    final ok =
        _currentError == null &&
        _newError == null &&
        AuthValidators.confirm(_password.text, _confirm.text) == null;
    if (!ok) return;

    setState(() => _busy = true);
    try {
      await AuthService.instance.changePassword(
        currentPassword: _current.text,
        newPassword: _password.text,
      );
      if (!mounted) return;
      AppHaptics.success(context);
      Navigator.of(context).pop(true);
    } on AuthFailure catch (e) {
      if (!mounted) return;
      AppHaptics.error(context);
      setState(() {
        _busy = false;
        _error = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final currentFailure = _error?.kind == AuthFailureKind.invalidCredentials
        ? _error?.message
        : null;
    final newFailure = _error?.kind == AuthFailureKind.weakPassword
        ? _error?.message
        : null;
    final confirmError = (_submitted || _confirmTouched)
        ? AuthValidators.confirm(_password.text, _confirm.text)
        : null;
    final matches = _confirm.text.isNotEmpty && _confirm.text == _password.text;

    return AyrePageScaffold(
      title: 'Change password',
      backEnabled: !_busy,
      children: [
        Text(
          'Enter your current password, then your new one twice.',
          style: AppTypo.reading(t),
        ),
        const SizedBox(height: AppSpace.xl),
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthField(
                label: 'Current password',
                controller: _current,
                hint: 'Your current password',
                password: true,
                autofillHints: const [AutofillHints.password],
                errorText:
                    currentFailure ?? (_submitted ? _currentError : null),
                enabled: !_busy,
                onChanged: (_) => setState(() => _error = null),
              ),
              const SizedBox(height: AppSpace.lg),
              AuthField(
                label: 'New password',
                controller: _password,
                hint: 'Create a new password',
                password: true,
                autofillHints: const [AutofillHints.newPassword],
                errorText: newFailure ?? (_submitted ? _newError : null),
                enabled: !_busy,
                onChanged: (_) => setState(() => _error = null),
              ),
              const SizedBox(height: AppSpace.sm),
              PasswordChecklist(
                check: _check,
                hasPassword: _password.text.isNotEmpty,
                canCompareEmail: _email.trim().isNotEmpty,
              ),
              const SizedBox(height: AppSpace.lg),
              AuthField(
                label: 'Confirm new password',
                controller: _confirm,
                hint: 'Re-enter your new password',
                password: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                errorText: confirmError,
                enabled: !_busy,
                onChanged: (_) => setState(() {
                  _confirmTouched = true;
                  _error = null;
                }),
                onSubmitted: (_) => _busy ? null : _submit(),
              ),
              if (matches) ...[
                const SizedBox(height: AppSpace.xs),
                Text(
                  'Passwords match',
                  style: AppTypo.caption(t, color: t.positiveText),
                ),
              ],
            ],
          ),
        ),
        if (_error != null && currentFailure == null && newFailure == null) ...[
          const SizedBox(height: AppSpace.md),
          AuthMessage(message: _error!.message),
        ],
        const SizedBox(height: AppSpace.xl),
        AyreButton(
          label: 'Update password',
          busy: _busy,
          onPressed: _busy ? null : _submit,
        ),
        const SizedBox(height: AppSpace.sm),
        AyreButton(
          label: 'Cancel',
          kind: AyreButtonKind.outline,
          onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}
