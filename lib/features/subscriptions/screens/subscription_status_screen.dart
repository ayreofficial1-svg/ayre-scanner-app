import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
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

  @override
  void initState() {
    super.initState();
    // Plans are only needed to turn the product ID into the store's plan name.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _service.plans.isEmpty &&
          !_service.busy &&
          (!widget.restoreFirst ||
              _service.entitlement == EntitlementState.active)) {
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

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
        snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
      );
  }

  Future<void> _manage() async {
    setState(() => _manageError = null);
    final url = defaultTargetPlatform == TargetPlatform.iOS
        ? kIosManageSubscriptionsUrl
        : kAndroidManageSubscriptionsUrl;
    try {
      if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      // The device may not be able to open the store page.
    }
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
      _toast(message);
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
        final retry =
            _service.statusUnconfirmed ||
            entitlement == EntitlementState.pending;
        return AyrePageScaffold(
          title: widget.restoreFirst ? 'Restore purchases' : 'Subscription',
          children: [
            if (widget.restoreFirst) ...[
              RowGroup(children: [restoreRow]),
              const SizedBox(height: AppSpace.sectionGap),
            ],
            AyreCard(
              featured: true,
              notch: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_checking)
                    const AyreChip(label: 'Checking…', tone: ChipTone.attention)
                  else
                    switch (entitlement) {
                      EntitlementState.active => const AyreChip(
                        label: 'Active',
                        tone: ChipTone.brand,
                        dot: true,
                      ),
                      EntitlementState.pending => const AyreChip(
                        label: 'Purchase pending',
                        tone: ChipTone.attention,
                      ),
                      EntitlementState.unknown => const AyreChip(
                        label: 'Checking…',
                        tone: ChipTone.attention,
                      ),
                      EntitlementState.inactive => AyreChip(
                        label: _service.statusUnconfirmed
                            ? 'Status unconfirmed'
                            : 'Not subscribed',
                        tone: _service.statusUnconfirmed
                            ? ChipTone.attention
                            : ChipTone.neutral,
                      ),
                    },
                  if (retry && _checkMessage != null) ...[
                    const SizedBox(height: AppSpace.xs),
                    Semantics(
                      liveRegion: true,
                      child: Text(_checkMessage!, style: AppTypo.body(t)),
                    ),
                  ] else if (entitlement == EntitlementState.pending &&
                      !_checking) ...[
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      'Your store is still approving this purchase.',
                      style: AppTypo.body(t, color: t.foregroundMuted),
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
                  if (retry)
                    PaywallTextAction(
                      label: 'Check status',
                      busy: _checking,
                      onTap: _service.busy || _checking ? null : _check,
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sectionGap),
            RowGroup(
              children: [
                SettingRow(
                  glyph: AyreGlyph.sliders,
                  title: 'Manage subscription',
                  externalLink: true,
                  subtitle: 'Change or cancel it in your store account.',
                  error: _manageError,
                  onTap: _manage,
                ),
                if (!widget.restoreFirst) restoreRow,
              ],
            ),
          ],
        );
      },
    );
  }
}
