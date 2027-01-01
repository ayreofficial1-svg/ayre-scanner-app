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
        final restoreLabel = _restoreFailed ? 'Retry restore' : 'Restore purchases';
        final restoreDetail = restoring
            ? 'Restoring…'
            : _restoreMessage ?? 'Get back a subscription you already bought.';
        final canRestore = !_service.busy && !_checking;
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
        // Keep a pending approval or an unavailable store on the check path.
        final prioritizeRestore = !active && !pending && !storeUnavailable &&
            (widget.restoreFirst || _service.statusUnconfirmed || _restoreFailed);
        return AyrePageScaffold(
          title: widget.restoreFirst ? 'Restore purchases' : 'Subscription',
          children: [
            AyreCard(
              featured: true,
              notch: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    Divider(height: AppSpace.xl, color: t.hairline),
                    if (planName != null) ...[
                      _PlanDetail('Plan', planName),
                      const SizedBox(height: AppSpace.s8),
                    ] else if (_service.checkingPlanName) ...[
                      Text('Checking plan…', style: AppTypo.hint(t)),
                      const SizedBox(height: AppSpace.s8),
                    ],
                    // Only show a date if the store reports it reliably.
                    if (expiresAt != null) ...[
                      _PlanDetail('Current period ends', formatDisplayDate(expiresAt)),
                      const SizedBox(height: AppSpace.s8),
                    ],
                    Semantics(
                      liveRegion: success,
                      child: Text(
                        _restored
                            ? '$subscriptionRestoredMessage. You have access to current picks and alerts.'
                            : 'You have access to current stock picks and recommendation alerts.',
                        style: AppTypo.body(t, color: t.foregroundMuted),
                      ),
                    ),
                    Divider(height: AppSpace.xl, color: t.hairline),
                    AyreButton(
                      label: 'Manage subscription',
                      glyph: AyreGlyph.external,
                      kind: AyreButtonKind.outline,
                      onPressed: _manage,
                    ),
                    const SizedBox(height: AppSpace.s8),
                    Semantics(
                      liveRegion: _manageError != null,
                      child: Text(
                        _manageError ?? 'Change or cancel it in your store account.',
                        textAlign: TextAlign.center,
                        style: AppTypo.hint(t, color: _manageError == null ? null : t.negativeText),
                      ),
                    ),
                  ],
                  if (prioritizeRestore) ...[
                    const SizedBox(height: AppSpace.s13),
                    AyreButton(
                      label: restoreLabel,
                      glyph: AyreGlyph.refresh,
                      busy: restoring,
                      onPressed: canRestore ? _restore : null,
                    ),
                    const SizedBox(height: AppSpace.s8),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        restoreDetail,
                        textAlign: TextAlign.center,
                        style: AppTypo.hint(t, color: _restoreFailed ? t.negativeText : null),
                      ),
                    ),
                  ],
                  if (retry) ...[
                    const SizedBox(height: AppSpace.s13),
                    AyreButton(
                      label: storeUnavailable ? 'Check store again' : 'Check status',
                      glyph: AyreGlyph.refresh,
                      kind: prioritizeRestore ? AyreButtonKind.outline : AyreButtonKind.primary,
                      busy: _checking,
                      onPressed: _service.busy || _checking ? null : _check,
                    ),
                  ],
                  if (entitlement == EntitlementState.inactive && !retry) ...[
                    const SizedBox(height: AppSpace.s13),
                    AyreButton(
                      label: 'View plans',
                      kind: prioritizeRestore ? AyreButtonKind.outline : AyreButtonKind.primary,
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
                if (!prioritizeRestore)
                  SettingRow(
                    glyph: AyreGlyph.refresh,
                    title: restoreLabel,
                    error: _restoreFailed ? _restoreMessage : null,
                    subtitle: restoreDetail,
                    enabled: canRestore,
                    onTap: canRestore ? _restore : null,
                  ),
                if (!active || _checking)
                  SettingRow(
                    glyph: AyreGlyph.sliders,
                    title: 'Manage subscription',
                    externalLink: true,
                    subtitle: 'Change or cancel it in your store account.',
                    error: _manageError,
                    onTap: _manage,
                  ),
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

class _PlanDetail extends StatelessWidget {
  const _PlanDetail(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return MergeSemantics(
      child: Wrap(
        spacing: AppSpace.s8,
        runSpacing: AppSpace.xxs,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(label, style: AppTypo.hint(t)),
          AyreText(value, style: AppTypo.bodyStrong(t)),
        ],
      ),
    );
  }
}
