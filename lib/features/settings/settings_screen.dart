import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ayre_scanner/core/device/device_info.dart';
import 'package:ayre_scanner/features/authentication/screens/change_password_screen.dart';
import 'package:ayre_scanner/features/authentication/screens/delete_account_screen.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/learning/screens/daily_concept_screen.dart'
    show showDailyLessonReminder;
import 'package:ayre_scanner/features/notifications/clear_alert_history.dart';
import 'package:ayre_scanner/features/notifications/notification_log.dart';
import 'package:ayre_scanner/features/notifications/push_service.dart';
import 'package:ayre_scanner/features/recommendations/access/recommendation_access.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/screens/paywall_screen.dart';
import 'package:ayre_scanner/features/subscriptions/screens/subscription_status_screen.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
import 'package:ayre_scanner/features/subscriptions/testing/paywall_toggle_row.dart';
import 'package:ayre_scanner/features/subscriptions/widgets/paywall_widgets.dart'
    show restoreOutcomeMessage;
import 'package:ayre_scanner/shared/animations/change_transition.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart'
    show formatDisplayDate;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';
import 'package:ayre_scanner/shared/theme/app_theme_controller.dart';

import 'credits_screen.dart';
import 'settings_store.dart';

/// Appearance, notification preferences, account, subscription and credits.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _restoreError = ValueNotifier<String?>(null);
  final _settingsError = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _restoreError.dispose();
    _settingsError.dispose();
    super.dispose();
  }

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
    _restoreError.value = null;
    final outcome = await service.restore();
    if (!mounted) return;
    if (outcome.kind == SubscriptionOutcomeKind.success) {
      AppHaptics.success(context);
    } else if (outcome.kind == SubscriptionOutcomeKind.failed &&
        outcome.failure?.silent != true) {
      AppHaptics.error(context);
    }
    final message = restoreOutcomeMessage(outcome);
    if (outcome.kind == SubscriptionOutcomeKind.failed) {
      _restoreError.value = message;
    } else if (message != null) {
      _toast(message);
    }
  }

  Future<void> _clearAlertHistory() async {
    if (await confirmClearAlertHistory(context) && mounted) {
      _toast('Alert history cleared');
    }
  }

  Future<void> _openNotificationSettings() async {
    _settingsError.value = null;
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
      _settingsError.value =
          'Open your phone’s Settings to manage notifications.';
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
    final settings = SettingsStore.instance;
    return AyrePageScaffold(
      title: 'Settings',
      children: [
        // ── Appearance ───────────────────────────────────────────────
        const AccountGroupLabel('Appearance'),
        const _AppearanceCard(),

        if (AppHaptics.supported) ...[
          const SizedBox(height: AppSpace.sectionGap),
          const AccountGroupLabel('Interactions'),
          RowGroup.account(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: settings.hapticsListenable,
                builder: (context, enabled, _) => _SwitchRow(
                  glyph: AyreGlyph.sliders,
                  title: 'Haptic feedback',
                  subtitle: 'Feel taps for selections and action results.',
                  value: enabled,
                  onChanged: settings.setHaptics,
                ),
              ),
            ],
          ),
        ],

        // ── Notifications ────────────────────────────────────────────
        ListenableBuilder(
          // Permission can change while the OS prompt is open.
          listenable: Listenable.merge([
            PushService.instance,
            settings.pushEnabledListenable,
            _settingsError,
          ]),
          builder: (context, _) {
            final push = PushService.instance;
            final pushBlocked = push.permissionDenied && settings.pushEnabled;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (push.available ||
                    push.dailyReminderAvailable ||
                    (kDebugMode && push.debugToken != null)) ...[
                  const SizedBox(height: AppSpace.sectionGap),
                  const AccountGroupLabel('Notifications'),
                  RowGroup.account(
                    children: [
                      if (push.available)
                        _SwitchRow(
                          glyph: AyreGlyph.bell,
                          title: 'Push notifications',
                          subtitle: pushBlocked
                              ? 'On in Investee · Blocked by your phone.'
                              : push.status,
                          value: settings.pushEnabled,
                          onChanged: push.setEnabledFromSettings,
                        ),
                      if (push.available && push.canRetry)
                        SettingRow(
                          glyph: AyreGlyph.bell,
                          title: 'Retry push notifications',
                          onTap: push.retry,
                        ),
                      if (push.available && (pushBlocked || push.quiet))
                        SettingRow(
                          glyph: AyreGlyph.sliders,
                          title: 'Open device settings',
                          externalLink: true,
                          subtitle:
                              _settingsError.value ??
                              'Manage permission on this phone.',
                          onTap: _openNotificationSettings,
                        ),
                      if (kDebugMode && push.debugToken != null)
                        RowGroup.standardRow(
                          SettingRow(
                            glyph: AyreGlyph.bell,
                            title: 'Show Firebase test token',
                            subtitle:
                                'For private single-device testing only.',
                            onTap: _showDebugToken,
                          ),
                        ),
                      if (push.dailyReminderAvailable)
                        const _DailyReminderRow(),
                    ],
                  ),
                ],
              ],
            );
          },
        ),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpace.sectionGap),
            const AccountGroupLabel('Saved alerts'),
            RowGroup.account(
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: settings.inAppAlertsListenable,
                  builder: (context, enabled, _) => _SwitchRow(
                    glyph: AyreGlyph.alerts,
                    title: 'Alert history',
                    subtitle:
                        'Save alerts on this device, even when push is off.',
                    value: enabled,
                    onChanged: settings.setInAppAlerts,
                  ),
                ),
                ListenableBuilder(
                  listenable: NotificationLog.instance.entriesListenable,
                  builder: (context, _) {
                    final saved = NotificationLog.instance.entries.length;
                    return SettingRow(
                      glyph: AyreGlyph.trash,
                      title: 'Clear alert history',
                      subtitle: saved == 0
                          ? 'No alerts saved on this device.'
                          : 'Remove $saved saved '
                                '${saved == 1 ? 'alert' : 'alerts'} '
                                'from this device.',
                      enabled: saved > 0,
                      onTap: saved > 0 ? _clearAlertHistory : null,
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        ListenableBuilder(
          // The delivery explanation also distinguishes pending purchases
          // from other locked states, even when access itself is unchanged.
          listenable: Listenable.merge([
            PushService.instance,
            settings.pushEnabledListenable,
            settings.inAppAlertsListenable,
            settings.newSignalAlertsListenable,
            RecommendationAccess.instance,
            SubscriptionService.instance,
          ]),
          builder: (context, _) {
            final push = PushService.instance;
            final pushBlocked = push.permissionDenied && settings.pushEnabled;
            final anyChannel =
                settings.inAppAlerts ||
                (push.available && settings.pushEnabled && !pushBlocked);
            // Recommendation alerts are part of the subscription. The stored
            // choice is kept and comes back when recommendations unlock.
            final access = RecommendationAccess.instance;
            final recommendationsLocked = !access.isUnlocked;
            final phone =
                push.available &&
                push.recommendationAlertsRegistered &&
                settings.pushEnabled;
            final route = switch ((phone, settings.inAppAlerts)) {
              (true, true) => 'Phone and history',
              (true, false) => 'Phone only',
              (false, true) => 'Saved here only',
              (false, false) => 'Waiting for phone delivery',
            };
            final paused = settings.newSignalAlerts
                ? 'Paused · Preference saved. '
                : '';
            final String delivery;
            if (access.isResolving) {
              delivery = 'Checking subscription access…';
            } else if (recommendationsLocked) {
              final store = SubscriptionService.instance;
              final reason = store.statusUnconfirmed
                  ? 'Check your subscription status.'
                  : store.entitlement == EntitlementState.pending
                  ? 'Purchase pending.'
                  : 'Requires a subscription.';
              delivery = '$paused$reason';
            } else if (!anyChannel) {
              delivery = push.available
                  ? '${paused}Turn on push notifications or alert history first.'
                  : '${paused}Turn on alert history first.';
            } else {
              delivery = settings.newSignalAlerts
                  ? pushBlocked
                        ? '$route · Phone delivery is blocked for new and revised stock picks.'
                        : '$route · New and revised stock picks.'
                  : 'Off · New and revised stock picks.';
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpace.sectionGap),
                const AccountGroupLabel('Subscription alerts'),
                RowGroup.account(
                  children: [
                    _SwitchRow(
                      glyph: AyreGlyph.trendUp,
                      title: 'Recommendation alerts',
                      subtitle: delivery,
                      value: settings.newSignalAlerts,
                      enabled: anyChannel && !recommendationsLocked,
                      onChanged: settings.setNewSignalAlerts,
                    ),
                  ],
                ),
                if (push.registered &&
                    settings.pushEnabled &&
                    RecommendationAccess.instance.isUnlocked)
                  const _GroupNote(
                    'You’ll still get exit updates and messages from our team.',
                  ),
              ],
            );
          },
        ),

        // ── Account ──────────────────────────────────────────────────
        ListenableBuilder(
          listenable: AuthService.instance.user,
          builder: (context, _) {
            final t = context.tokens;
            final user = AuthService.instance.currentUser;
            if (user == null) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpace.sectionGap),
                const AccountGroupLabel('Account'),
                RowGroup.account(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.md,
                        vertical: AppSpace.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Signed in as', style: AppTypo.caption(t)),
                          const SizedBox(height: AppSpace.xxs),
                          SelectableText(
                            user.email,
                            style: AppTypo.rowLabel(t),
                          ),
                        ],
                      ),
                    ),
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
              ],
            );
          },
        ),

        // ── Subscription ─────────────────────────────────────────────
        const SizedBox(height: AppSpace.sectionGap),
        const AccountGroupLabel('Subscription'),
        RowGroup.account(
          children: [
            const PlanStatusRow.settings(),
            ListenableBuilder(
              listenable: Listenable.merge([
                SubscriptionService.instance,
                _restoreError,
              ]),
              builder: (context, _) {
                final service = SubscriptionService.instance;
                final restoring =
                    service.operation == SubscriptionOperation.restoring;
                return SettingRow(
                  glyph: AyreGlyph.refresh,
                  title: _restoreError.value == null
                      ? 'Restore purchases'
                      : 'Retry restore',
                  subtitle: restoring
                      ? 'Restoring…'
                      : 'Get back a subscription you already bought.',
                  error: _restoreError.value,
                  enabled: !service.busy,
                  onTap: service.busy ? null : _restorePurchases,
                );
              },
            ),
          ],
        ),

        const PaywallTestingGroup(),

        // ── About ────────────────────────────────────────────────────
        const SizedBox(height: AppSpace.sectionGap),
        const AccountGroupLabel('About'),
        RowGroup.account(
          children: [
            ValueListenableBuilder<String?>(
              valueListenable: DeviceInfo.versionListenable,
              builder: (context, version, _) => SettingRow(
                glyph: AyreGlyph.about,
                title: 'Version',
                subtitle: version == null
                    ? null
                    : 'Include this when you contact support.',
                trailing: AyreText(
                  DeviceInfo.versionLabel,
                  style: AppTypo.num(
                    fontSize: AppTextScale.hint,
                    color: context.tokens.foregroundMuted,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ),
            SettingRow(
              glyph: AyreGlyph.equity,
              title: 'Credits',
              subtitle: 'App and company logos',
              onTap: () => Navigator.of(context)
                  .push(terminalRoute(builder: (_) => const CreditsScreen())),
            ),
          ],
        ),
      ],
    );
  }
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final settings = SettingsStore.instance;
    final theme = AppThemeController.of(context);
    return ValueListenableBuilder<AppTextSize>(
      valueListenable: settings.textSizeListenable,
      builder: (context, textSize, _) => AyreCard(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Theme', style: AppTypo.sectionHeading(t)),
            const SizedBox(height: AppSpace.xs),
            AyreSegmented<ThemeMode>(
              segments: const [
                AyreSegment(
                  value: ThemeMode.system,
                  label: 'System',
                  glyph: AyreGlyph.appearance,
                ),
                AyreSegment(
                  value: ThemeMode.light,
                  label: 'Light',
                  glyph: AyreGlyph.sun,
                ),
                AyreSegment(
                  value: ThemeMode.dark,
                  label: 'Dark',
                  glyph: AyreGlyph.moon,
                ),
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
              child: ChangeTransition(
                change: theme.themeMode,
                offset: const Offset(0, 3),
                child: Text(switch (theme.themeMode) {
                  ThemeMode.system => 'Matches your phone’s setting.',
                  ThemeMode.light => 'Always light.',
                  ThemeMode.dark => 'Always dark.',
                }, style: AppTypo.caption(t)),
              ),
            ),
            Divider(height: AppSpace.xl, color: t.hairline),
            Text('Text size', style: AppTypo.sectionHeading(t)),
            const SizedBox(height: AppSpace.s8),
            AyreSegmented<AppTextSize>(
              segments: [
                for (final size in AppTextSize.values)
                  AyreSegment(
                    value: size,
                    label: size.label,
                    preview: SizedBox(
                      height: MediaQuery.textScalerOf(context).scale(22),
                      child: Center(
                        child: Text(
                          'Aa',
                          style: TextStyle(
                            fontFamily: AppTypo.family,
                            fontWeight: FontWeight.w800,
                            fontSize:
                                AppTextScale.sectionHeading * size.scale,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
              value: textSize,
              onChanged: (size) {
                if (size == settings.textSize) return;
                settings.setTextSize(size);
              },
            ),
            const SizedBox(height: AppSpace.sm),
            Semantics(
              liveRegion: true,
              child: ChangeTransition(
                change: textSize,
                offset: const Offset(0, 3),
                child: Text(switch (textSize) {
                  AppTextSize.compact => 'Small · 10% smaller than Default.',
                  AppTextSize.standard =>
                    'Default · Follows your phone’s text size.',
                  AppTextSize.large => 'Large · 10% larger than Default.',
                }, style: AppTypo.caption(t)),
              ),
            ),
            if (textSize != AppTextSize.standard) ...[
              const SizedBox(height: AppSpace.xxs),
              Text(
                'Default follows your phone’s text size.',
                style: AppTypo.caption(t),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The lesson reminder uses the local device schedule independently of stock alerts.
class _DailyReminderRow extends StatefulWidget {
  const _DailyReminderRow();

  @override
  State<_DailyReminderRow> createState() => _DailyReminderRowState();
}

class _DailyReminderRowState extends State<_DailyReminderRow>
    with WidgetsBindingObserver {
  late Future<TimeOfDay?> _time;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _time = PushService.instance.getDailyReminderTime();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _refresh() {
    if (!mounted) return;
    final schedule = PushService.instance.getDailyReminderTime();
    setState(() {
      _time = schedule;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<TimeOfDay?>(
    future: _time,
    builder: (context, snapshot) {
      final time = snapshot.data;
      return SettingRow(
        glyph: AyreGlyph.learn,
        title: 'Daily lesson reminder',
        subtitle: snapshot.connectionState != ConnectionState.done
            ? 'Checking schedule…'
            : time == null
            ? 'Off · Choose a time on this device'
            : PushService.instance.permissionDenied
            ? '${time.format(context)} local time · Check notification permission on your phone.'
            : 'On · ${time.format(context)} local time',
        onTap: () async {
          await showDailyLessonReminder(context);
          _refresh();
        },
      );
    },
  );
}

/// Profile and Settings read the same live store status.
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
          EntitlementState.active =>
            service.checkingPlanName
                ? 'Active · Checking plan…'
                : service.activePlanName ?? 'Active',
          EntitlementState.pending => 'Purchase pending',
          EntitlementState.unknown || EntitlementState.inactive =>
            service.statusUnconfirmed ? 'Status unconfirmed' : 'Free',
        };
        final t = context.tokens;
        final expires = service.entitlement == EntitlementState.active
            ? service.expiresAt?.toLocal()
            : null;
        final pending = service.entitlement == EntitlementState.pending;
        return SettingRow(
          glyph: AyreGlyph.lock,
          title: pending
              ? status
              : _profile
              ? 'Plan · $status'
              : 'Subscription',
          subtitle: pending
              ? 'Your store is still approving this purchase.'
              : expires != null
              ? 'Current period ends ${formatDisplayDate(expires)}'
              : _profile
              ? 'Subscription and purchases'
              : status,
          titleColor: pending ? t.warningInk : null,
          status: !_profile && expires != null ? status : null,
          trailing: !_profile && expires != null
              ? AyreText(status, style: AppTypo.fieldLabel(t, color: t.link))
              : null,
          onTap: () {
            if (service.entitlement != EntitlementState.inactive ||
                service.statusUnconfirmed) {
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
