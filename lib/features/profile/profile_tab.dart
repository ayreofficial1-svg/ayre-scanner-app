import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/features/authentication/services/account_session.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/authentication/services/email_verification.dart';
import 'package:ayre_scanner/features/authentication/widgets/auth_widgets.dart'
    show AuthMessage;
import 'package:ayre_scanner/features/authentication/widgets/verification_banner.dart'
    show EmailVerificationChip, showVerificationActions;
import 'package:ayre_scanner/features/legal/screens/grievance_screen.dart';
import 'package:ayre_scanner/features/legal/screens/legal_hub_screen.dart';
import 'package:ayre_scanner/features/notifications/notification_log.dart';
import 'package:ayre_scanner/features/notifications/notifications_screen.dart';
import 'package:ayre_scanner/features/settings/settings_screen.dart';
import 'package:ayre_scanner/shared/animations/change_transition.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_avatar.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_masthead.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/layout/ayre_tab_scroll.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'edit_profile_screen.dart';
import 'faq_screen.dart';
import 'support_screen.dart' show SupportScreen;

/// Account and support shortcuts, with the sign-out action kept separate.
class ProfileTab extends StatefulWidget {
  const ProfileTab({
    super.key,
    required this.accountName,
    required this.marketData,
    this.onPreviewTutorial,
    this.onOpenReports,
    this.settingsKey,
    this.scrollController,
  });

  final String accountName;
  final MarketDataService marketData;
  final VoidCallback? onPreviewTutorial;
  final VoidCallback? onOpenReports;
  final Key? settingsKey;

  /// Optional controller for the tab's scroll view (A2: re-tap scrolls to
  /// top). Null keeps the previous behaviour.
  final ScrollController? scrollController;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool _signingOut = false;
  bool _signOutFailed = false;

  String? get _email {
    final email = AuthService.instance.currentUser?.email;
    return (email == null || email.isEmpty) ? null : email;
  }

  /// The shell resolves the saved name over the session's, so what it hands
  /// down wins; the session value only covers the moment before it has one.
  String get _name {
    final resolved = widget.accountName.trim().isNotEmpty
        ? widget.accountName.trim()
        : (AuthService.instance.currentUser?.displayName.trim() ?? '');
    return resolved.isEmpty ? 'Your account' : resolved;
  }

  void _push(Widget screen) {
    Navigator.of(context).push(terminalRoute(builder: (_) => screen));
  }

  Future<void> _editProfile() async {
    final updated = await Navigator.of(context).push<String>(
      terminalRoute(
        builder: (_) => EditProfileScreen(displayName: _name, handle: _email),
      ),
    );
    if (updated == null || !mounted) return;
    AppHaptics.success(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
      snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
    );
  }

  Future<void> _confirmSignOut() async {
    if (_signingOut) return;
    final uid = AuthService.instance.currentUser?.uid;
    final confirmed = await showAyreSheet<bool>(
      context: context,
      useRootNavigator: true,
      builder: (_) => const _SignOutSheet(),
    );
    if (!mounted ||
        confirmed != true ||
        AuthService.instance.currentUser?.uid != uid) {
      return;
    }

    setState(() {
      _signingOut = true;
      _signOutFailed = false;
    });
    // The startup gate returns to Sign in by itself once the account signs
    // out, and clears the navigation stack.
    final signedOut = await AccountSession.signOut();
    if (!mounted) return;
    setState(() {
      _signingOut = false;
      _signOutFailed = !signedOut;
    });
    if (!signedOut) AppHaptics.error(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    const tone = AyreMastTone.profile;
    final p = tone.paletteOf(t);
    final auth = AuthService.instance;
    final verification = EmailVerificationService.instance;

    return AyreTabScroll(
      controller: widget.scrollController,
      // The tour needs the Settings anchor even below a tall profile card.
      eager: widget.settingsKey != null,
      header: AyreMasthead.tab(
        tone: tone,
        height: 92,
        child: Semantics(
          header: true,
          child: Text('Profile', style: AppTypo.pageTitle(t, color: p.ink)),
        ),
      ),
      children: [
        const SizedBox(height: AppSpace.md),
        RowGroup.account(
          children: [
            ListenableBuilder(
              listenable: auth.user,
              builder: (context, _) => _IdentityRow(
                name: _name,
                email: _email,
                verified: auth.currentUser?.emailVerified,
                onTap: auth.currentUser == null ? null : _editProfile,
              ),
            ),
            const PlanStatusRow.profile(),
          ],
        ),
        ListenableBuilder(
          listenable: Listenable.merge([auth.user, verification]),
          builder: (context, _) {
            final user = auth.currentUser;
            if (user == null ||
                user.emailVerified ||
                verification.bannerVisible) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: AppSpace.s13),
              child: RowGroup.account(
                children: [
                  SettingRow(
                    glyph: AyreGlyph.mail,
                    title: 'Verify your email',
                    subtitle: 'Resend the link or confirm you’ve opened it.',
                    onTap: () => showVerificationActions(context),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: AppSpace.sectionGap),
        const AccountGroupLabel('Alerts and settings'),
        RowGroup.account(
          children: [
            ListenableBuilder(
              listenable: NotificationLog.instance,
              builder: (context, _) {
                final unread = NotificationLog.instance.hasUnread;
                return SettingRow(
                  glyph: AyreGlyph.bell,
                  title: 'Alert history',
                  subtitle: 'Alerts saved on this device',
                  status: unread ? 'New' : null,
                  trailing: unread
                      ? const AyreChip(label: 'New', tone: ChipTone.badge)
                      : null,
                  onTap: () => _push(const NotificationsScreen()),
                );
              },
            ),
            SettingRow(
              key: widget.settingsKey,
              glyph: AyreGlyph.sliders,
              title: 'Settings',
              subtitle: 'Appearance, notifications and account',
              onTap: () => _push(const SettingsScreen()),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sectionGap),
        const AccountGroupLabel('Help'),
        RowGroup.account(
          children: [
            SettingRow(
              glyph: AyreGlyph.support,
              title: 'Help and support',
              subtitle: 'Contact us or replay the introduction',
              onTap: () => _push(
                SupportScreen(onPreviewTutorial: widget.onPreviewTutorial),
              ),
            ),
            SettingRow(
              glyph: AyreGlyph.about,
              title: 'FAQ',
              subtitle: 'Answers to common questions',
              onTap: () => _push(
                FaqScreen(
                  marketData: widget.marketData,
                  onOpenReports: widget.onOpenReports,
                ),
              ),
            ),
            SettingRow(
              glyph: AyreGlyph.flag,
              title: 'Make a complaint',
              subtitle: 'Grievance redressal and how to escalate',
              onTap: () => _push(const GrievanceScreen()),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sectionGap),
        const AccountGroupLabel('Legal'),
        RowGroup.account(
          children: [
            SettingRow(
              glyph: AyreGlyph.shield,
              title: 'Legal and disclosures',
              subtitle: 'Terms, privacy, risk and analyst information',
              onTap: () => _push(LegalHubScreen(marketData: widget.marketData)),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sectionGap),
        if (_signOutFailed) ...[
          const AuthMessage(
            message:
                'Couldn’t sign out. You’re still signed in on this device.',
          ),
          const SizedBox(height: AppSpace.s8),
        ],
        AyreButton(
          glyph: AyreGlyph.signOut,
          kind: AyreButtonKind.outline,
          label: _signingOut
              ? 'Signing out'
              : _signOutFailed
              ? 'Retry sign out'
              : 'Sign out',
          busy: _signingOut,
          onPressed: _signingOut ? null : _confirmSignOut,
        ),
      ],
    );
  }
}

/// Editing and opening the subscription are separate targets in one card.
class _IdentityRow extends StatelessWidget {
  const _IdentityRow({
    required this.name,
    required this.email,
    required this.verified,
    required this.onTap,
  });

  final String name;
  final String? email;

  /// Null when nobody is signed in, so no verification state is shown.
  final bool? verified;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    final editStyle = AppTypo.rowLabel(t, color: t.link).copyWith(
      decoration: TextDecoration.underline,
      decorationColor: t.link,
    );
    final edit = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AyreIcon(AyreGlyph.edit, size: 18, color: t.link),
        const SizedBox(width: AppSpace.xs),
        Flexible(child: Text('Edit', style: editStyle)),
      ],
    );
    final content = Padding(
      padding: const EdgeInsets.all(AppSpace.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const avatarSize = 40.0;
          const indent = avatarSize + AppSpace.sm;
          final nameStyle = AppTypo.sectionHeading(t);
          final emailStyle = AppTypo.caption(t);
          final available = constraints.maxWidth - indent;
          final editWidth = onTap == null
              ? 0.0
              : 18.0 +
                    2 * AppSpace.xs +
                    singleLineTextWidth(context, 'Edit', editStyle);
          // Give long addresses and enlarged type the full width below.
          final inline =
              widestWordWidth(context, name, nameStyle) + editWidth <= available &&
              (email == null ||
                  singleLineTextWidth(context, email!, emailStyle) + editWidth <=
                      available);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AyreAvatar(
                    initials: initialsFor(name),
                    size: avatarSize,
                    fontSize: AppTextScale.rowLabel,
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AyreText(name, style: nameStyle),
                        if (inline && email != null) ...[
                          const SizedBox(height: AppSpace.xxs),
                          AyreText(email!, style: emailStyle),
                        ],
                      ],
                    ),
                  ),
                  if (inline && onTap != null) ...[
                    const SizedBox(width: AppSpace.s8),
                    SizedBox(width: editWidth - AppSpace.s8, child: edit),
                  ],
                ],
              ),
              if (!inline && email != null) ...[
                const SizedBox(height: AppSpace.s8),
                AyreText(email!, style: emailStyle),
              ],
              if (verified != null || (!inline && onTap != null))
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    top: AppSpace.s8,
                    start: inline ? indent : 0,
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.s8,
                    children: [
                      if (verified != null)
                        ChangeTransition(
                          change: verified!,
                          offset: const Offset(0, 3),
                          child: EmailVerificationChip(verified: verified!),
                        ),
                      if (!inline && onTap != null) edit,
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
    return Semantics(
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      label: [
        if (onTap != null) 'Edit profile',
        name,
        ?email,
        if (verified != null)
          verified! ? 'Email verified' : 'Email not verified',
      ].join(', '),
      child: onTap == null
          ? content
          : PressableScaleRow(onTap: onTap!, child: content),
    );
  }
}

class _SignOutSheet extends StatelessWidget {
  const _SignOutSheet();

  @override
  Widget build(BuildContext context) {
    return AyreSheet(
      title: 'Sign out?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Signing out clears saved alerts on this phone. '
            'You’ll need your email and password to sign back in on this device.',
            style: AppTypo.reading(context.tokens),
          ),
          const SizedBox(height: AppSpace.s21),
          AyreButton(
            label: 'Cancel',
            kind: AyreButtonKind.outline,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          const SizedBox(height: AppSpace.s13),
          AyreButton(
            label: 'Sign out',
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
  }
}
