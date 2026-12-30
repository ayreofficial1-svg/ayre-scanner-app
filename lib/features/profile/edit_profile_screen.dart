import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/authentication/services/auth_validators.dart';
import 'package:ayre_scanner/features/authentication/widgets/auth_widgets.dart';
import 'package:ayre_scanner/features/authentication/widgets/verification_banner.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Only the display name is editable. It is saved on the account itself, so it
/// follows the person to a new phone or a reinstall. The email is read-only.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.displayName,
    required this.handle,
  });

  final String displayName;
  final String? handle;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final String _initial;
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _initial = widget.displayName;
    _name = TextEditingController(text: _initial)
      ..addListener(() => setState(() => _saveError = null));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _dirty => _name.text.trim() != _initial.trim();
  String? get _problem => AuthValidators.name(_name.text);
  bool get _valid => _problem == null;

  Future<void> _save() async {
    if (_saving || !_dirty || !_valid) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await AuthService.instance.updateDisplayName(_name.text);
    } on AuthFailure catch (e) {
      if (!mounted) return;
      AppHaptics.error(context);
      setState(() {
        _saving = false;
        _saveError = e.message;
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final canSave = _dirty && _valid && !_saving;

    return AyrePageScaffold(
      title: 'Edit profile',
      backEnabled: !_saving,
      children: [
        AuthField(
          label: 'Display name',
          controller: _name,
          hint: 'How the app should address you',
          enabled: !_saving,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          errorText: _dirty && !_valid ? _problem : _saveError,
          onSubmitted: canSave ? (_) => _save() : null,
        ),
        if (widget.handle case final email? when email.isNotEmpty) ...[
          const SizedBox(height: AppSpace.md),
          ValueListenableBuilder(
            valueListenable: AuthService.instance.user,
            builder: (context, user, _) => AyreCard(
              padding: const EdgeInsets.all(AppSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.xs,
                    children: [
                      Text('Sign-in email', style: AppTypo.rowLabel(t)),
                      if (user != null)
                        EmailVerificationChip(verified: user.emailVerified),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s8),
                  SelectableText(email, style: AppTypo.sectionHeading(t)),
                  const SizedBox(height: AppSpace.s8),
                  Text(
                    'This email identifies your account and can’t be edited here.',
                    style: AppTypo.caption(t),
                  ),
                  if (user != null && !user.emailVerified)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AuthTextLink(
                        label: 'Verify your email',
                        onTap: _saving
                            ? null
                            : () => showVerificationActions(context),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpace.s21),
        AyreButton(
          label: _saveError == null ? 'Save' : 'Retry',
          busy: _saving,
          onPressed: canSave ? _save : null,
        ),
        const SizedBox(height: AppSpace.s13),
        AyreButton(
          label: 'Cancel',
          kind: AyreButtonKind.outline,
          onPressed: _saving ? null : () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}
