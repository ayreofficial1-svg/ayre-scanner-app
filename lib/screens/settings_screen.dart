import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../main.dart';
import '../services/auth_service.dart';
import '../services/device_info.dart';
import '../services/push_service.dart';
import '../services/recommendation_access.dart';
import '../services/settings_store.dart';
import '../services/subscription_models.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_haptics.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_page_header.dart';
import '../widgets/clear_alert_history.dart';
import '../widgets/paywall_widgets.dart' show restoreOutcomeMessage;
import 'change_password_screen.dart';
import 'credits_screen.dart';
import 'delete_account_screen.dart';
import 'paywall_screen.dart';
import 'subscription_status_screen.dart';
// TEMPORARY (paywall test toggle) — remove before production
import 'testing/paywall_toggle_row.dart';

/// Appearance, notification preferences, account, subscription and credits.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AuthUser? get _user => AuthService.instance.currentUser;

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
        snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
      );
  }

  Future<void> _changePassword() async {
    final changed = await Navigator.of(
      context,
    ).push<bool>(terminalRoute(builder: (_) => const ChangePasswordScreen()));
    if (changed == true && mounted) _toast('Password updated');
  }

  Future<void> _restorePurchases() async {
    final service = SubscriptionService.instance;
    if (service.busy) return;
    final outcome = await service.restore();
    if (!mounted) return;
    if (outcome.kind == SubscriptionOutcomeKind.success) {
      AppHaptics.success(context);
    } else if (outcome.kind == SubscriptionOutcomeKind.failed &&
        outcome.failure?.silent != true) {
      AppHaptics.error(context);
    }
    final message = restoreOutcomeMessage(outcome);
    if (message != null) _toast(message);
  }

  Future<void> _clearAlertHistory() async {
    if (await confirmClearAlertHistory(context) && mounted) {
      _toast('Alert history cleared');
    }
  }

  Future<void> _openNotificationSettings() async {
    try {
      final opened = await DeviceInfo.channel.invokeMethod<bool>(
        'openNotificationSettings',
      );
      if (opened == true) {
        return;
      }
    } on PlatformException {
      // The device may restrict access to Settings.
    } on MissingPluginException {
      // Older host builds may not register the channel.
    }
    if (mounted) {
      _toast('Turn on notifications in your phone’s Settings.');
    }
  }

  Future<void> _showDebugToken() async {
    if (!kDebugMode) return;
    final token = PushService.instance.debugToken;
    if (token == null) return;
    await showDialog<void>(
      context: context,
      animationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: AppMotion.controlChange,
              reverseDuration: AppMotion.buttonPress,
              curve: AppMotion.ease,
              reverseCurve: AppMotion.easeInOut,
            ),
      builder: (dialogContext) => AlertDialog(
        title: const Text('Firebase test device'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Use this token only in your Firebase console to test this '
                'device. Keep it out of messages and screenshots.',
              ),
              const SizedBox(height: AppSpace.md),
              SelectableText(token),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final settings = SettingsStore.instance;
    final theme = AppThemeController.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        settings,
        AuthService.instance.user,
        SubscriptionService.instance,
      ]),
      builder: (context, _) => AyrePageScaffold(
        title: 'Settings',
        children: [
          // ── Appearance ───────────────────────────────────────────────
          const _SettingsGroupLabel('Appearance'),
          AyreCard(
            borderColor: AppTheme.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Theme', style: AppTypo.rowLabel(t)),
                const SizedBox(height: AppSpace.sm),
                AyreSegmented<ThemeMode>(
                  segments: const [
                    AyreSegment(value: ThemeMode.system, label: 'System'),
                    AyreSegment(value: ThemeMode.light, label: 'Light'),
                    AyreSegment(value: ThemeMode.dark, label: 'Dark'),
                  ],
                  value: theme.themeMode,
                  onChanged: (mode) {
                    if (mode == theme.themeMode) return;
                    theme.setThemeMode(mode);
                  },
                ),
                const SizedBox(height: AppSpace.sm),
                AppMotion.resize(
                  context,
                  duration: AppMotion.controlChange,
                  curve: AppMotion.ease,
                  alignment: AlignmentDirectional.topStart,
                  child: Text(switch (theme.themeMode) {
                    ThemeMode.system => 'Matches your phone’s setting.',
                    ThemeMode.light => 'Always light.',
                    ThemeMode.dark => 'Always dark.',
                  }, style: AppTypo.caption(t)),
                ),
                const SizedBox(height: AppSpace.s21),
                Text('Text size', style: AppTypo.rowLabel(t)),
                const SizedBox(height: AppSpace.s8),
                AyreSegmented<AppTextSize>(
                  segments: [
                    for (final size in AppTextSize.values)
                      AyreSegment(value: size, label: size.label),
                  ],
                  value: settings.textSize,
                  onChanged: (size) {
                    if (size == settings.textSize) return;
                    settings.setTextSize(size);
                  },
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  'Changes apply immediately.',
                  style: AppTypo.caption(t),
                ),
              ],
            ),
          ),

          if (AppHaptics.supported) ...[
            const SizedBox(height: AppSpace.sectionGap),
            const _SettingsGroupLabel('Interactions'),
            RowGroup(
              children: [
                _SwitchRow(
                  glyph: AyreGlyph.sliders,
                  title: 'Haptic feedback',
                  subtitle: 'Feel taps for selections and action results.',
                  value: settings.haptics,
                  onChanged: settings.setHaptics,
                ),
              ],
            ),
          ],

          // ── Notifications ────────────────────────────────────────────
          const SizedBox(height: AppSpace.sectionGap),
          const _SettingsGroupLabel('Notifications'),
          ListenableBuilder(
            // Push availability and permission can change after this
            // screen opens (the OS prompt resolves asynchronously), and
            // the saved-alert count changes as alerts arrive.
            listenable: Listenable.merge([
              PushService.instance,
              NotificationLog.instance,
              RecommendationAccess.instance,
            ]),
            builder: (context, _) {
              final push = PushService.instance;
              final saved = NotificationLog.instance.entries.length;
              final pushBlocked =
                  push.permissionDenied && settings.pushEnabled;
              final anyChannel =
                  settings.inAppAlerts ||
                  (push.available && settings.pushEnabled);
              // Recommendation alerts are part of the subscription. The stored
              // choice is kept and comes back when recommendations unlock.
              final recommendationsLocked =
                  RecommendationAccess.instance.isLocked;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RowGroup(
                    children: [
                      if (push.available)
                        _SwitchRow(
                          glyph: AyreGlyph.bell,
                          title: 'Push notifications',
                          subtitle: push.status,
                          value: settings.pushEnabled,
                          onChanged: push.setEnabledFromSettings,
                        ),
                      if (push.available && push.canRetry)
                        SettingRow(
                          glyph: AyreGlyph.bell,
                          title: 'Try again',
                          onTap: push.retry,
                        ),
                      if (push.available && (pushBlocked || push.quiet))
                        SettingRow(
                          glyph: AyreGlyph.sliders,
                          title: 'Open device settings',
                          subtitle:
                              'Come back to the app after changing this.',
                          onTap: _openNotificationSettings,
                        ),
                      if (kDebugMode && push.debugToken != null)
                        SettingRow(
                          glyph: AyreGlyph.bell,
                          title: 'Show Firebase test token',
                          subtitle: 'For private single-device testing only.',
                          onTap: _showDebugToken,
                        ),
                      _SwitchRow(
                        glyph: AyreGlyph.alerts,
                        title: 'Alert history',
                        subtitle: 'Keep a list of alerts in the app.',
                        value: settings.inAppAlerts,
                        onChanged: settings.setInAppAlerts,
                      ),
                      _SwitchRow(
                        glyph: AyreGlyph.trendUp,
                        title: 'Recommendation alerts',
                        subtitle: recommendationsLocked
                            ? 'Available with a subscription.'
                            : 'New and revised recommendations.',
                        value: settings.newSignalAlerts,
                        // Governs both the in-app list and push, so it
                        // stays usable while either of them is on.
                        enabled: anyChannel && !recommendationsLocked,
                        onChanged: settings.setNewSignalAlerts,
                      ),
                      SettingRow(
                        glyph: AyreGlyph.trash,
                        title: 'Clear alert history',
                        subtitle: saved == 0
                            ? 'No alerts saved on this device.'
                            : 'Remove $saved saved '
                                  '${saved == 1 ? 'alert' : 'alerts'} '
                                  'from this device.',
                        enabled: saved > 0,
                        onTap: saved > 0 ? _clearAlertHistory : null,
                      ),
                    ],
                  ),
                  if (push.registered && settings.pushEnabled &&
                      RecommendationAccess.instance.isUnlocked)
                    const _GroupNote(
                      'You’ll still get exit updates and messages from our team.',
                    ),
                ],
              );
            },
          ),

          // ── Account ──────────────────────────────────────────────────
          if (_user != null) ...[
            const SizedBox(height: AppSpace.sectionGap),
            const _SettingsGroupLabel('Account'),
            RowGroup(
              children: [
                SettingRow(
                  glyph: AyreGlyph.lock,
                  title: 'Change password',
                  subtitle: 'Enter your current password and a new one.',
                  onTap: _changePassword,
                ),
                SettingRow(
                  glyph: AyreGlyph.trash,
                  title: 'Delete account',
                  subtitle: 'Permanently remove your account.',
                  danger: true,
                  onTap: () {
                    Navigator.of(context).push(
                      terminalRoute(
                        builder: (_) => const DeleteAccountScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            _GroupNote('Signed in as ${_user!.email}.'),
          ],

          // ── Subscription ─────────────────────────────────────────────
          const SizedBox(height: AppSpace.sectionGap),
          const _SettingsGroupLabel('Subscription'),
          Builder(
            builder: (context) {
              final service = SubscriptionService.instance;
              final restoring =
                  service.operation == SubscriptionOperation.restoring;
              return RowGroup(
                children: [
                  const PlanStatusRow.settings(),
                  SettingRow(
                    glyph: AyreGlyph.refresh,
                    title: 'Restore purchases',
                    subtitle: restoring
                        ? 'Restoring…'
                        : 'Get back a subscription you already bought.',
                    enabled: !service.busy,
                    onTap: service.busy ? null : _restorePurchases,
                  ),
                ],
              );
            },
          ),

          // TEMPORARY (paywall test toggle) — remove before production
          const PaywallTestingGroup(),

          // ── About ────────────────────────────────────────────────────
          const SizedBox(height: AppSpace.sectionGap),
          const _SettingsGroupLabel('About'),
          RowGroup(
            children: [
              SettingRow(
                glyph: AyreGlyph.about,
                title: 'Version',
                subtitle: 'Include this when you contact support.',
                trailing: AyreText(
                  DeviceInfo.versionLabel,
                  style: AppTypo.num(
                    fontSize: AppTextScale.hint,
                    color: t.foregroundMuted,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
              SettingRow(
                glyph: AyreGlyph.equity,
                title: 'Credits',
                subtitle: 'App and company logos',
                onTap: () => Navigator.of(context).push(
                  terminalRoute(builder: (_) => const CreditsScreen()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Show the actual store entitlement even when the testing toggle is off.
class PlanStatusRow extends StatelessWidget {
  const PlanStatusRow.profile({super.key}) : _profile = true;
  const PlanStatusRow.settings({super.key}) : _profile = false;

  final bool _profile;

  @override
  Widget build(BuildContext context) {
    final service = SubscriptionService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final status = switch (service.entitlement) {
          EntitlementState.active => 'Active',
          EntitlementState.pending => 'Purchase pending',
          EntitlementState.unknown => 'Checking…',
          EntitlementState.inactive => 'Free',
        };
        final t = context.tokens;
        final free = t.isDark && service.entitlement == EntitlementState.inactive;
        final pending = service.entitlement == EntitlementState.pending;
        return SettingRow(
          glyph: AyreGlyph.lock,
          title: pending
              ? status
              : _profile ? 'Plan: $status' : 'Subscription',
          subtitle: pending
              ? 'Your store is still approving this purchase.'
              : null,
          titleColor: free && _profile ? t.highlight : null,
          status: _profile || pending ? null : status,
          trailing: _profile || pending
              ? null
              : AyreText(
                  status,
                  style: AppTypo.hint(t, color: free ? t.highlight : null),
                  textAlign: TextAlign.end,
                ),
          onTap: () {
            if (service.entitlement == EntitlementState.active) {
              Navigator.of(context).push(
                terminalRoute(builder: (_) => const SubscriptionStatusScreen()),
              );
            } else {
              PaywallScreen.open(context);
            }
          },
        );
      },
    );
  }
}

class _SettingsGroupLabel extends StatelessWidget {
  const _SettingsGroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => SectionLabel(
    label: label,
    eyebrow: true,
    padding: const EdgeInsets.only(bottom: AppSpace.s8),
  );
}

/// A short explanation under a group — the iOS "group footer".
class _GroupNote extends StatelessWidget {
  const _GroupNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        AppSpace.xs,
        AppSpace.md,
        0,
      ),
      child: AyreText(text, style: AppTypo.caption(context.tokens)),
    );
  }
}

/// Every toggle carries a one-line description of what it changes, and a switch
/// as its disclosure affordance.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.glyph,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final AyreGlyph glyph;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// A dependent switch reads as inactive when nothing can deliver it, rather
  /// than vanishing.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SettingRow(
      glyph: glyph,
      title: title,
      subtitle: subtitle,
      enabled: enabled,
      toggled: value && enabled,
      onTap: enabled
          ? () {
              onChanged(!value);
              // Read the new preference so turning feedback off is silent.
              AppHaptics.selection(context);
            }
          : null,
      trailing: ExcludeFocus(
        child: IgnorePointer(
          child: AyreSwitch(
            value: value && enabled,
            onChanged: enabled ? onChanged : null,
          ),
        ),
      ),
    );
  }
}
