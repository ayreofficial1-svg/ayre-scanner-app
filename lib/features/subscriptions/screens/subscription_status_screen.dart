import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:ayre_scanner/features/profile/support_screen.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/screens/paywall_screen.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_config.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
import 'package:ayre_scanner/features/subscriptions/widgets/paywall_widgets.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart'
    show formatDisplayDate;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

Future<bool> openSubscriptionManagement() async {
  final url = defaultTargetPlatform == TargetPlatform.iOS
      ? kIosManageSubscriptionsUrl
      : kAndroidManageSubscriptionsUrl;
  try {
    return await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}

/// What a subscriber sees: the status, the plan, a link to manage it in the
/// store, and Restore purchases.
class SubscriptionStatusScreen extends StatefulWidget {
  const SubscriptionStatusScreen({super.key, this.restoreFirst = false});

  final bool restoreFirst;

  @override
  State<SubscriptionStatusScreen> createState() =>
      _SubscriptionStatusScreenState();
}

class _SubscriptionStatusScreenState extends State<SubscriptionStatusScreen> {
  final SubscriptionService _service = SubscriptionService.instance;
  bool _checking = false;
  String? _checkMessage;
  String? _restoreMessage;
  bool _restoreFailed = false;
  String? _manageError;
  bool _restored = false;
  late final bool _openedPending;

  @override
  void initState() {
    super.initState();
    _openedPending = _service.entitlement == EntitlementState.pending;
    // Plans are only needed to turn the product ID into the store's plan name.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _service.plans.isEmpty &&
          !_service.busy &&
          _service.entitlement == EntitlementState.active) {
        _service.loadPlans();
      }
    });
  }

  Future<void> _check() async {
    if (_service.busy || _checking) return;
    setState(() {
      _checking = true;
      _checkMessage = null;
    });
    var timedOut = false;
    await _service.refresh().timeout(
      kEntitlementResolveTimeout,
      onTimeout: () {
        timedOut = true;
      },
    );
    if (!mounted) return;
    setState(() {
      _checking = false;
      _checkMessage = timedOut
          ? 'The store hasn’t responded yet. Try again in a moment.'
          : _service.statusUnconfirmed
          ? 'The store couldn’t confirm a plan. Try Restore purchases.'
          : _service.entitlement == EntitlementState.pending
          ? 'Still waiting for store approval.'
          : null;
    });
    if (_service.entitlement == EntitlementState.active &&
        _service.plans.isEmpty &&
        !_service.busy) {
      await _service.loadPlans();
    }
  }

  Future<void> _manage() async {
    setState(() => _manageError = null);
    if (await openSubscriptionManagement()) return;
    if (mounted) {
      setState(
        () => _manageError =
            'Couldn’t open your store. Tap Manage subscription to retry.',
      );
    }
  }

  Future<void> _restore() async {
    if (_service.busy || _checking) return;
    setState(() {
      _restoreMessage = null;
      _restoreFailed = false;
      _checkMessage = null;
    });
    final outcome = await _service.restore();
    if (!mounted) return;
    if (outcome.kind == SubscriptionOutcomeKind.success) {
      AppHaptics.success(context);
    } else if (outcome.kind == SubscriptionOutcomeKind.failed &&
        outcome.failure?.silent != true) {
      AppHaptics.error(context);
    }
    final message = restoreOutcomeMessage(outcome);
    if (message == null) return;
    if (outcome.kind == SubscriptionOutcomeKind.success) {
      setState(() => _restored = true);
      if (_service.plans.isEmpty && !_service.busy) await _service.loadPlans();
    } else {
      setState(() {
        _restoreMessage = message;
        _restoreFailed = outcome.kind == SubscriptionOutcomeKind.failed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final t = context.tokens;
        final entitlement = _service.entitlement;
        final planName = _service.activePlanName;
        final expiresAt = entitlement == EntitlementState.active
            ? _service.expiresAt?.toLocal()
            : null;
        final restoring = _service.operation == SubscriptionOperation.restoring;
        final active = entitlement == EntitlementState.active;
        final success = active && (_restored || _openedPending);
        final restoreRow = SettingRow(
          glyph: AyreGlyph.refresh,
          title: _restoreFailed ? 'Retry restore' : 'Restore purchases',
          error: _restoreFailed ? _restoreMessage : null,
          subtitle: restoring
              ? 'Restoring…'
              : _restoreMessage ??
                    'Get back a subscription you already bought.',
          enabled: !_service.busy && !_checking,
          onTap: _service.busy || _checking ? null : _restore,
        );
        final pending = entitlement == EntitlementState.pending;
        final retry = _service.statusUnconfirmed || pending;
        final storeUnavailable = _service.statusUnconfirmed &&
            _service.lastFailure?.kind == SubscriptionFailureKind.storeUnavailable;
        final (heading, glyph) = switch (entitlement) {
          _ when _checking => ('Checking…', AyreGlyph.refresh),
          EntitlementState.active => ('Subscription active', AyreGlyph.check),
          EntitlementState.pending => ('Purchase pending', AyreGlyph.delayed),
          _ when storeUnavailable => ('Store unavailable', AyreGlyph.disconnected),
          _ when retry => ('Status unconfirmed', AyreGlyph.about),
          _ => ('Not subscribed', AyreGlyph.report),
        };
        final needsAttention = retry && !_checking;
        return AyrePageScaffold(
          title: widget.restoreFirst ? 'Restore purchases' : 'Subscription',
          children: [
            if (widget.restoreFirst) ...[
              RowGroup.account(children: [restoreRow]),
              const SizedBox(height: AppSpace.sectionGap),
            ],
            AyreCard(
              featured: true,
              notch: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: needsAttention ? t.neutralSoft : t.accentSoft,
                          borderRadius: AppShape.field,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpace.sm),
                          child: AyreIcon(
                            glyph,
                            color: needsAttention ? t.neutralText : t.accentInk,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: Semantics(
                          header: true,
                          liveRegion: true,
                          child: Text(heading, style: AppTypo.sectionTitle(t)),
                        ),
                      ),
                    ],
                  ),
                  if (retry && _checkMessage != null) ...[
                    const SizedBox(height: AppSpace.xs),
                    Semantics(
                      liveRegion: true,
                      child: Text(_checkMessage!, style: AppTypo.body(t)),
                    ),
                  ] else if (pending && !_checking) ...[
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      'Your picks will appear on Home when the store confirms your purchase. '
                      'You can close this page while you wait.',
                      style: AppTypo.body(t, color: t.foregroundMuted),
                    ),
                  ],
                  if (!_checking &&
                      !active &&
                      !pending &&
                      (_checkMessage == null || !retry)) ...[
                    const SizedBox(height: AppSpace.s8),
                    Text(
                      storeUnavailable
                          ? 'The store didn’t respond. Check again before choosing another plan.'
                          : retry
                          ? 'If you already paid, restore your purchase before choosing another plan.'
                          : 'Weekly reports and Learn are free. A plan adds current picks and alerts.',
                      style: AppTypo.body(t, color: t.foregroundMuted),
                    ),
                  ],
                  if (active && !_checking) ...[
                    const SizedBox(height: AppSpace.s8),
                    Semantics(
                      liveRegion: success,
                      child: Text(
                        _restored
                            ? '$subscriptionRestoredMessage. You have access to current picks and alerts.'
                            : 'You have access to current stock picks and recommendation alerts.',
                        style: AppTypo.body(t, color: t.foregroundMuted),
                      ),
                    ),
                  ],
                  if (planName != null) ...[
                    const SizedBox(height: AppSpace.s13),
                    AyreText(planName, style: AppTypo.sectionTitle(t)),
                  ] else if (_service.checkingPlanName) ...[
                    const SizedBox(height: AppSpace.xs),
                    Text('Checking plan…', style: AppTypo.hint(t)),
                  ],
                  // Only when the platform reports it reliably.
                  if (expiresAt != null) ...[
                    const SizedBox(height: AppSpace.xs),
                    AyreText(
                      'Current period ends ${formatDisplayDate(expiresAt)}',
                      style: AppTypo.hint(t),
                    ),
                  ],
                  if (retry) ...[
                    const SizedBox(height: AppSpace.s13),
                    AyreButton(
                      label: storeUnavailable ? 'Check store again' : 'Check status',
                      glyph: AyreGlyph.refresh,
                      busy: _checking,
                      onPressed: _service.busy || _checking ? null : _check,
                    ),
                  ],
                  if (entitlement == EntitlementState.inactive && !retry) ...[
                    const SizedBox(height: AppSpace.s13),
                    AyreButton(
                      label: 'View plans',
                      onPressed: _service.busy || _checking
                          ? null
                          : () => PaywallScreen.open(context),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sectionGap),
            RowGroup.account(
              children: [
                if (!widget.restoreFirst && !active) restoreRow,
                SettingRow(
                  glyph: AyreGlyph.sliders,
                  title: 'Manage subscription',
                  externalLink: true,
                  subtitle: 'Change or cancel it in your store account.',
                  error: _manageError,
                  onTap: _manage,
                ),
                if (!widget.restoreFirst && active) restoreRow,
                SettingRow(
                  glyph: AyreGlyph.support,
                  title: 'Help and support',
                  subtitle: 'Get help with a purchase or restore.',
                  onTap: () => Navigator.of(context).push(
                    terminalRoute<void>(builder: (_) => const SupportScreen()),
                  ),
                ),
              ],
            ),
            if (entitlement == EntitlementState.inactive && retry) ...[
              const SizedBox(height: AppSpace.sectionGap),
              AyreButton(
                label: 'View plans',
                kind: AyreButtonKind.outline,
                onPressed: _service.busy || _checking
                    ? null
                    : () => PaywallScreen.open(context),
              ),
            ] else if (success || retry) ...[
              const SizedBox(height: AppSpace.sectionGap),
              AyreButton(
                label: success ? 'Done' : 'Close',
                kind: success ? AyreButtonKind.primary : AyreButtonKind.outline,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ],
        );
      },
    );
  }
}
