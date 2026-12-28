import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/features/authentication/services/account_session.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/authentication/services/email_verification.dart';
import 'package:ayre_scanner/features/authentication/widgets/verification_banner.dart'
    show showVerificationActions;
import 'package:ayre_scanner/features/legal/screens/grievance_screen.dart';
import 'package:ayre_scanner/features/legal/screens/legal_hub_screen.dart';
import 'package:ayre_scanner/features/notifications/notification_log.dart';
import 'package:ayre_scanner/features/notifications/notifications_screen.dart';
import 'package:ayre_scanner/features/settings/settings_screen.dart';
import 'package:ayre_scanner/shared/components/ayre_avatar.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/feedback/busy_indicator.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_masthead.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/layout/ayre_tab_scroll.dart';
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
    this.scrollController,
  });

  final String accountName;
  final MarketDataService marketData;
  final VoidCallback? onPreviewTutorial;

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
      header: AyreMastScaffold(
        mast: AyreMasthead.tab(
          tone: tone,
          overlap: AppShape.mastOverlap,
          child: Semantics(
            header: true,
            child: Text(
              'Profile',
              style: AppTypo.pageTitle(t, color: p.ink),
            ),
          ),
        ),
        overlapChild: ListenableBuilder(
          listenable: auth.user,
          builder: (context, _) => _IdentityCard(
            name: _name,
            email: _email,
            verified: auth.currentUser?.emailVerified,
            onTap: auth.currentUser == null ? null : _editProfile,
          ),
        ),
      ),
      children: [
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
              child: RowGroup(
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
        const SectionLabel(label: 'Account', eyebrow: true),
        ListenableBuilder(
          listenable: NotificationLog.instance,
          builder: (context, _) {
            final unread = NotificationLog.instance.hasUnread;
            return RowGroup(
              children: [
                SettingRow(
                  glyph: AyreGlyph.bell,
                  title: 'Alert history',
                  subtitle: 'Alerts saved on this device',
                  status: unread ? 'New' : null,
                  trailing: unread
                      ? const AyreChip(label: 'New', tone: ChipTone.badge)
                      : null,
                  onTap: () => _push(const NotificationsScreen()),
                ),
                SettingRow(
                  glyph: AyreGlyph.sliders,
                  title: 'Settings',
                  subtitle: 'Appearance, notifications and account',
                  onTap: () => _push(const SettingsScreen()),
                ),
                const PlanStatusRow.profile(),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpace.sectionGap),
        const SectionLabel(label: 'Help', eyebrow: true),
        RowGroup(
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
              onTap: () => _push(const FaqScreen()),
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
        const SectionLabel(label: 'Legal', eyebrow: true),
        RowGroup(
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
        RowGroup(
          children: [
            SettingRow(
              glyph: AyreGlyph.signOut,
              title: _signOutFailed ? 'Retry sign out' : 'Sign out',
              error: _signOutFailed
                  ? 'Couldn’t sign out. You’re still signed in on this device.'
                  : null,
              enabled: !_signingOut,
              trailing: _signingOut
                  ? const AyreBusyIndicator(
                      semanticsLabel: 'Signing out',
                      size: 16,
                      strokeWidth: 2,
                    )
                  : null,
              onTap: _signingOut ? null : _confirmSignOut,
            ),
          ],
        ),
      ],
    );
  }
}

/// The identity row: avatar, name, email and verification state. The whole
/// card is the "Edit profile" control, so there is no separate button.
class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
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
      child: AyreCard(
        onTap: onTap,
        strongShadow: true,
        notch: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(15) > 19;
            final avatar = AyreAvatar(
              initials: initialsFor(name),
              size: compact ? 44 : 55,
              fontSize: 17,
              square: true,
            );
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AyreText(name, style: AppTypo.cardTitle(t)),
                if (email != null) ...[
                  const SizedBox(height: AppSpace.xxs),
                  AyreText(
                    email!,
                    style: AppTypo.body(t, color: t.foregroundMuted),
                  ),
                ],
                if (verified != null) ...[
                  const SizedBox(height: AppSpace.xs),
                  AyreChip(
                    label: verified! ? 'Verified' : 'Unverified',
                    tone: verified! ? ChipTone.brand : ChipTone.attention,
                    glyph: verified! ? AyreGlyph.check : null,
                  ),
                ],
              ],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    avatar,
                    if (compact)
                      const Spacer()
                    else ...[
                      const SizedBox(width: AppSpace.s13),
                      Expanded(child: details),
                    ],
                    if (onTap != null) ...[
                      const SizedBox(width: AppSpace.xs),
                      AyreIcon(
                        AyreGlyph.edit,
                        size: 18,
                        color: t.foregroundMuted,
                      ),
                    ],
                  ],
                ),
                if (compact) ...[const SizedBox(height: AppSpace.xs), details],
              ],
            );
          },
        ),
      ),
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
