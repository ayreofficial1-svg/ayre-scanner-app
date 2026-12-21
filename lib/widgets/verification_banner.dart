import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/auth_service.dart';
import '../services/email_verification.dart';
import '../theme/app_theme.dart';
import 'ayre_icons.dart';

const verifiedEmailLabel = 'I’ve verified my email';

/// Shows a dismissible "verify your email" banner above [child] while the
/// account is unverified. A server-required prompt stays until verified.
///
/// The tree shape never changes whether or not the banner is showing, so the
/// tabs below keep their state when it appears or goes away.
class VerificationBannerHost extends StatelessWidget {
  const VerificationBannerHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final service = EmailVerificationService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final visible = service.bannerVisible;
        return LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              if (visible)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight / 2,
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

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message)),
      snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
    );
}

/// Runs "Resend" with the shared cooldown and tells the user what happened.
Future<void> resendVerification(BuildContext context) async {
  final service = EmailVerificationService.instance;
  if (!service.canResend) return;
  final failure = await service.resend();
  if (!context.mounted) return;
  if (failure == null) {
    HapticFeedback.mediumImpact();
  } else {
    HapticFeedback.heavyImpact();
  }
  _toast(
    context,
    failure == null
        ? 'Verification email sent. Check your inbox and spam folder.'
        : failure.message,
  );
}

/// Runs "I've verified" and tells the user what happened.
Future<void> checkVerification(BuildContext context) async {
  final service = EmailVerificationService.instance;
  if (service.checking) return;
  final result = await service.recheck();
  if (!context.mounted) return;
  if (result == VerifyCheck.verified) HapticFeedback.mediumImpact();
  if (result == VerifyCheck.failed) HapticFeedback.heavyImpact();
  _toast(context, switch (result) {
    VerifyCheck.verified => 'Your email is verified. Thank you.',
    VerifyCheck.notYet =>
      "Not verified yet. Open the link in the email, then try again.",
    VerifyCheck.failed =>
      "Couldn’t check right now. Check your connection and try again.",
  });
}

class _VerificationBanner extends StatelessWidget {
  const _VerificationBanner({required this.service});

  final EmailVerificationService service;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final email = AuthService.instance.currentUser?.email ?? '';
    final isRequired = service.isRequired;

    final resendLabel = service.sending
        ? 'Sending…'
        : (service.cooldown > 0
              ? 'Resend in ${service.cooldown}s'
              : 'Resend email');

    // Reserve space for the longest label, including at larger text sizes.
    Widget stableLabel(String current, String longest) => Stack(
      alignment: Alignment.center,
      children: [
        Opacity(opacity: 0, child: AyreText(longest)),
        AyreText(current),
      ],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.gutterOf(context),
        AppSpace.xs,
        AppSpace.gutterOf(context),
        AppSpace.xs,
      ),
      child: Material(
        color: t.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppShape.card,
          side: BorderSide(color: t.hairline),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.md,
            AppSpace.sm,
            AppSpace.xs,
            AppSpace.xs,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AyreIcon(
                  AyreGlyph.mail,
                  size: 16,
                  color: isRequired ? t.neutralText : t.accentInk,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Please verify your email',
                      style: AppTypo.bodyStrong(t, color: t.textPrimary),
                    ),
                    const SizedBox(height: AppSpace.xxs),
                    AyreText(
                      email.isEmpty
                          ? 'Open the link we emailed you.'
                          : email.length > 24
                              ? 'Open the link we emailed to\n$email.'
                              : 'Open the link we emailed to $email.',
                      style: AppTypo.body(t, color: t.foregroundMuted),
                    ),
                    Wrap(
                      children: [
                        TextButton(
                          onPressed: service.canResend
                              ? () => resendVerification(context)
                              : null,
                          child: stableLabel(
                            resendLabel,
                            'Resend in ${EmailVerificationService.cooldownSeconds}s',
                          ),
                        ),
                        TextButton(
                          onPressed: service.checking
                              ? null
                              : () => checkVerification(context),
                          child: stableLabel(
                            service.checking ? 'Checking…' : verifiedEmailLabel,
                            verifiedEmailLabel,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (!isRequired)
                IconButton(
                  tooltip: 'Dismiss email verification reminder',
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
      ),
    );
  }
}
