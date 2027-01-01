import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/authentication/services/email_verification.dart';
import 'package:ayre_scanner/features/authentication/widgets/auth_widgets.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

const verifiedEmailLabel = 'I’ve verified my email';

/// The account overview and editor use the same verification treatment.
class EmailVerificationChip extends StatelessWidget {
  const EmailVerificationChip({super.key, required this.verified});

  final bool verified;

  @override
  Widget build(BuildContext context) => AyreChip(
    label: verified ? 'Verified' : 'Unverified',
    tone: verified ? ChipTone.brand : ChipTone.attention,
    glyph: verified ? AyreGlyph.check : null,
  );
}

/// Shows a dismissible "verify your email" banner above [child] while the
/// account is unverified. A server-required prompt stays until verified.
///
/// The tree shape never changes whether or not the banner is showing, so the
/// tabs below keep their state when it appears or goes away.
class VerificationBannerHost extends StatelessWidget {
  const VerificationBannerHost({
    super.key,
    required this.child,
    this.showBanner = true,
  });

  final bool showBanner;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final service = EmailVerificationService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final visible = showBanner && service.bannerVisible;
        return LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              if (visible)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight * .32,
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: SingleChildScrollView(
                      primary: false,
                      child: _VerificationBanner(service: service),
                    ),
                  ),
                ),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: visible,
                  child: child,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// On Home the reminder follows the greeting in the page's scroll view.
class HomeVerificationBanner extends StatelessWidget {
  const HomeVerificationBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final service = EmailVerificationService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => service.bannerVisible
          ? _VerificationBanner(service: service, inline: true)
          : const SizedBox.shrink(),
    );
  }
}

/// Profile uses the same sheet if the reminder has already been dismissed.
Future<void> showVerificationActions(BuildContext context) async {
  await showAyreSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (_) => const _VerificationActions(),
  );
}

class _VerificationActions extends StatefulWidget {
  const _VerificationActions();

  @override
  State<_VerificationActions> createState() => _VerificationActionsState();
}

class _VerificationActionsState extends State<_VerificationActions> {
  final service = EmailVerificationService.instance;
  String? _feedback;
  bool _failed = false;
  bool _resendFeedback = false;

  Future<void> _resend() async {
    if (!service.canResend || service.checking) return;
    setState(() => _feedback = null);
    final failure = await service.resend();
    if (!mounted) return;
    if (failure == null) {
      AppHaptics.success(context);
    } else {
      AppHaptics.error(context);
    }
    setState(() {
      _failed = failure != null;
      _resendFeedback = true;
      _feedback =
          failure?.message ?? 'Email sent. Check your inbox and spam folder.';
    });
  }

  Future<void> _check() async {
    if (service.checking || service.sending) return;
    setState(() => _feedback = null);
    final result = await service.recheck();
    if (!mounted) return;
    if (result == VerifyCheck.verified && !service.isRequired) {
      AppHaptics.success(context);
      if (ModalRoute.isCurrentOf(context) == true) Navigator.of(context).pop();
      return;
    }
    if (result == VerifyCheck.failed) AppHaptics.error(context);
    setState(() {
      _failed = result == VerifyCheck.failed;
      _resendFeedback = false;
      _feedback = _failed
          ? 'Couldn’t check your email. Check your connection and try again.'
          : 'Open the link in your email, then check again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final user = AuthService.instance.currentUser;
        final email = user?.email ?? '';
        final verified = user?.emailVerified == true && !service.isRequired;
        return AyreSheet(
          title: verified ? 'Email verified' : 'Verify your email',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (verified)
                AyreButton(
                  label: 'Done',
                  onPressed: () => Navigator.of(context).pop(),
                )
              else ...[
                Text(
                  email.isEmpty
                      ? 'Open the link in your inbox.'
                      : 'Open the link sent to $email',
                  style: AppTypo.body(t),
                ),
                if (_feedback != null && !_resendFeedback) ...[
                  const SizedBox(height: AppSpace.sm),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _feedback!,
                      style: AppTypo.body(
                        t,
                        color: _failed ? t.negativeText : t.textPrimary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpace.s21),
                AyreButton(
                  label: verifiedEmailLabel,
                  busy: service.checking,
                  onPressed: service.checking || service.sending
                      ? null
                      : _check,
                ),
                if (_feedback != null && _resendFeedback) ...[
                  const SizedBox(height: AppSpace.md),
                  AuthMessage(
                    message: _feedback!,
                    glyph: _failed ? null : AyreGlyph.check,
                  ),
                ],
                const SizedBox(height: AppSpace.s8),
                ValueListenableBuilder<int>(
                  valueListenable: service.cooldownListenable,
                  builder: (_, seconds, _) => ResendStatus.button(
                    label: 'Resend email',
                    seconds: seconds,
                    kind: AyreButtonKind.outline,
                    busy: service.sending,
                    onPressed: service.canResend && !service.checking
                        ? _resend
                        : null,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _VerificationBanner extends StatelessWidget {
  const _VerificationBanner({required this.service, this.inline = false});

  final bool inline;

  final EmailVerificationService service;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: inline ? 0 : AppSpace.gutterOf(context),
        vertical: AppSpace.xs,
      ),
      child: Material(
        color: t.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppShape.card,
          side: BorderSide(color: t.hairline),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextButton.icon(
                icon: AyreIcon(AyreGlyph.mail, size: 18, color: t.link),
                style: TextButton.styleFrom(
                  alignment: AlignmentDirectional.centerStart,
                  minimumSize: const Size.square(AppSpace.minTarget),
                ),
                onPressed: () => showVerificationActions(context),
                label: Text(
                  service.isRequired
                      ? 'Email verification required'
                      : 'Verify your email',
                  style: AppTypo.bodyStrong(
                    t,
                    color: t.link,
                  ).copyWith(decoration: TextDecoration.underline),
                ),
              ),
            ),
            if (!service.isRequired)
              IconButton(
                tooltip: 'Dismiss email verification reminder',
                style: IconButton.styleFrom(
                  minimumSize: const Size.square(AppSpace.minTarget),
                ),
                icon: AyreIcon(
                  AyreGlyph.close,
                  size: 16,
                  color: t.foregroundMuted,
                ),
                onPressed: service.dismiss,
              ),
          ],
        ),
      ),
    );
  }
}
