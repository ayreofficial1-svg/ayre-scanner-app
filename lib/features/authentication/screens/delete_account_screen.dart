import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/authentication/services/account_session.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/authentication/widgets/auth_widgets.dart';
import 'package:ayre_scanner/features/subscriptions/screens/subscription_status_screen.dart'
    show openSubscriptionManagement;
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Permanently deletes the signed-in account.
///
/// Reached from Settings → Account. The password is asked for again so a
/// borrowed, unlocked phone can't remove an account with one stray tap. When
/// deletion succeeds the account signs out by itself, the startup gate returns
/// to Sign in and clears the navigation stack, so there is nothing to pop here.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final TextEditingController _password = TextEditingController();
  bool _busy = false;
  String? _error;
  bool _openingStore = false;
  bool _storeFailed = false;

  Future<void> _manageSubscription() async {
    if (_openingStore || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _openingStore = true;
      _storeFailed = false;
    });
    final opened = await openSubscriptionManagement();
    if (!mounted) return;
    setState(() {
      _openingStore = false;
      _storeFailed = !opened;
    });
  }

  @override
  void initState() {
    super.initState();
    _password.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  bool get _canDelete => _password.text.isNotEmpty && !_busy && !_openingStore;

  Future<void> _delete() async {
    if (!_canDelete) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AccountSession.deleteAccount(password: _password.text);
      if (mounted) AppHaptics.success(context);
    } on AuthFailure catch (e) {
      if (!mounted) return;
      AppHaptics.error(context);
      setState(() {
        _busy = false;
        _error = e.message;
      });
      return;
    }
    if (!mounted) return;
    // Normally the gate has already replaced this screen. If the sign-out
    // event is slow, don't leave a spinner running.
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final email = AuthService.instance.currentUser?.email ?? '';

    return AyrePageScaffold(
      title: 'Delete account',
      backEnabled: !_busy,
      children: [
        Text(
          'Delete your account?',
          style: AppTypo.sectionTitle(t, color: t.negativeText),
        ),
        const SizedBox(height: AppSpace.s8),
        AyreText(
          email.isEmpty
              ? 'This permanently deletes your Investee account.'
              : 'This permanently deletes the account for',
          style: AppTypo.body(t),
        ),
        if (email.isNotEmpty) ...[
          const SizedBox(height: AppSpace.xxs),
          AyreText(email, selectable: true, style: AppTypo.bodyStrong(t)),
        ],
        const SizedBox(height: AppSpace.md),
        RowGroup.account(
          children: const [
            _Consequence(
              glyph: AyreGlyph.account,
              title: 'Your sign-in is removed',
              subtitle: 'Your name, email and password are deleted.',
            ),
            _Consequence(
              glyph: AyreGlyph.learn,
              title: 'Your learning data is cleared',
              subtitle:
                  'Lesson progress, notes and journal entries are removed from '
                  'this device.',
            ),
            _Consequence(
              glyph: AyreGlyph.bell,
              title: 'Alerts stop on this device',
              subtitle:
                  'Saved alerts are cleared from this phone. '
                  'Your daily reminder is cancelled.',
            ),
            _Consequence(
              glyph: AyreGlyph.about,
              title: 'This can’t be undone',
              subtitle:
                  'To use Investee again you will need to create a new '
                  'account.',
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        AyreCard(
          color: t.warningSoft,
          padding: const EdgeInsets.all(AppSpace.s13),
          radius: AppRadius.control,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Store billing continues',
                style: AppTypo.rowLabel(t, color: t.warningInk),
              ),
              const SizedBox(height: AppSpace.xxs),
              Text(
                'Deleting your account won’t cancel a subscription. '
                'Cancel it in your app store to stop future charges.',
                style: AppTypo.body(t),
              ),
              const SizedBox(height: AppSpace.s13),
              AyreButton(
                label: 'Manage subscription',
                glyph: AyreGlyph.external,
                kind: AyreButtonKind.outline,
                busy: _openingStore,
                onPressed: _busy ? null : _manageSubscription,
              ),
              if (_storeFailed) ...[
                const SizedBox(height: AppSpace.s8),
                const AuthMessage(
                  message: 'Couldn’t open your store. Try again or manage '
                      'subscriptions in your app store account.',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s13),
        AuthField(
          label: 'Confirm your password',
          controller: _password,
          password: true,
          enabled: !_busy,
          hint: 'Your current password',
          errorText: _error,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
        const SizedBox(height: AppSpace.md),
        AyreButton(
          label: 'Delete account',
          kind: AyreButtonKind.destructive,
          glyph: AyreGlyph.trash,
          busy: _busy,
          onPressed: _canDelete ? _delete : null,
        ),
        const SizedBox(height: AppSpace.sm),
        AyreButton(
          label: 'Keep my account',
          kind: AyreButtonKind.outline,
          onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

/// One line in the "what happens" list. Not tappable, so no chevron.
class _Consequence extends StatelessWidget {
  const _Consequence({
    required this.glyph,
    required this.title,
    required this.subtitle,
  });

  final AyreGlyph glyph;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) =>
      SettingRow(glyph: glyph, title: title, subtitle: subtitle);
}
