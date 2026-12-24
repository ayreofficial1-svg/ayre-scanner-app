import 'package:flutter/material.dart';

import '../onboarding/plan_choice.dart';
import '../services/subscription_config.dart' show kEntitlementResolveTimeout;
import '../services/subscription_models.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_haptics.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_page_header.dart';
import '../widgets/paywall_widgets.dart';
import 'subscription_status_screen.dart';

/// The paywall: benefits, the plans the store returns, Subscribe, Restore
/// purchases and the renewal disclosure. Opened full-screen on the root
/// navigator so the dock is covered; Back simply closes it.
///
/// Someone who is already subscribed sees the status screen instead.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({
    super.key,
    this.onboardingChoice,
    this.showSample = true,
  });

  /// Home already displays the example alongside its View plans button.
  final bool showSample;

  /// Home has just refreshed and matched these terms after registration.
  final PlanChoice? onboardingChoice;

  /// Opens the paywall above everything, including the dock.
  static Future<void> open(
    BuildContext context, {
    PlanChoice? onboardingChoice,
    bool showSample = true,
  }) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      terminalRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PaywallScreen(
          onboardingChoice: onboardingChoice,
          showSample: showSample,
        ),
      ),
    );
  }

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  final SubscriptionService _service = SubscriptionService.instance;

  SubscriptionPlan? _choice;
  bool _openedActive = false;
  bool _loadedOnce = false;
  bool _restoreIntent = false;
  bool _purchaseIntent = false;
  String? _confirmation;
  bool _checking = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    if (widget.onboardingChoice == null) {
      final shown = _service.suggestedPlan;
      if (shown != null && shown.hasBillingTerms) _choice = shown;
    }
    _loadedOnce = widget.onboardingChoice != null;
    _openedActive = _service.entitlement == EntitlementState.active;
    _service.addListener(_onService);
    if (!_openedActive && !_loadedOnce) {
      // After the first frame so listeners elsewhere are not notified while
      // the tree is building.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadPlans();
      });
    }
  }

  @override
  void dispose() {
    _service.removeListener(_onService);
    super.dispose();
  }

  /// A purchase that completes while this screen is open (including one that
  /// was waiting for approval) is confirmed here.
  void _onService() {
    if (!mounted || _openedActive || _confirmation != null) return;
    if (_service.entitlement == EntitlementState.active) {
      _confirm(
        _restoreIntent ? subscriptionRestoredMessage : 'You’re subscribed',
      );
    }
  }

  void _confirm(String text) {
    if (_confirmation != null) return;
    if (_purchaseIntent || _restoreIntent || _checking) {
      AppHaptics.success(context);
    }
    setState(() => _confirmation = text);
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (mounted &&
          ModalRoute.isCurrentOf(context) == true &&
          !MediaQuery.accessibleNavigationOf(context)) {
        Navigator.of(context).maybePop();
      }
    });
  }

  Future<void> _loadPlans() async {
    if (_message != null) setState(() => _message = null);
    await _service.loadPlans();
    if (mounted) setState(() => _loadedOnce = true);
  }

  SubscriptionPlan? _selectedPlan(List<SubscriptionPlan> plans) {
    if (plans.isEmpty) return null;
    final choice = _choice;
    if (choice != null) {
      // Always purchase the fresh store object. A changed price, trial or
      // payment schedule must be explicitly accepted by selecting again.
      return plans
          .where(
            (p) =>
                p.selectionId == choice.selectionId &&
                p.offer == choice.offer &&
                p.currencyCode == choice.currencyCode &&
                p.billingCycles == choice.billingCycles,
          )
          .firstOrNull;
    }
    final requested = widget.onboardingChoice;
    if (requested != null) return matchChoice(plans, requested);
    final suggested = _service.suggestedPlan;
    return suggested != null && suggested.hasBillingTerms
        ? suggested
        : plans.first;
  }

  Future<void> _purchase(SubscriptionPlan plan) async {
    // A tap on an old frame must never buy a replacement offer.
    if (!_service.plans.contains(plan) ||
        !plan.hasBillingTerms ||
        !_loadedOnce ||
        _service.busy ||
        _service.entitlement != EntitlementState.inactive) {
      return;
    }
    setState(() {
      _message = null;
      _restoreIntent = false;
      _purchaseIntent = true;
    });
    final outcome = await _service.purchase(plan);
    _purchaseIntent = false;
    if (!mounted || _confirmation != null) return;
    if (outcome.kind == SubscriptionOutcomeKind.failed &&
        outcome.failure?.silent != true) {
      AppHaptics.error(context);
      setState(() {
        _message =
            outcome.failure?.message ?? SubscriptionFailure.unknownMessage;
      });
    }
  }

  Future<void> _restore() async {
    if (_service.busy) return;
    setState(() {
      _message = null;
      _restoreIntent = true;
    });
    final outcome = await _service.restore();
    if (!mounted || _confirmation != null) return;
    switch (outcome.kind) {
      case SubscriptionOutcomeKind.success:
        _confirm(subscriptionRestoredMessage);
      case SubscriptionOutcomeKind.nothingFound:
        setState(() {
          _restoreIntent = false;
          _message = restoreOutcomeMessage(outcome);
        });
      case SubscriptionOutcomeKind.failed:
        if (outcome.failure?.silent != true) AppHaptics.error(context);
        setState(() {
          _restoreIntent = false;
          if (outcome.failure?.silent != true) {
            _message = restoreOutcomeMessage(outcome);
          }
        });
      case SubscriptionOutcomeKind.pending:
      case SubscriptionOutcomeKind.cancelled:
      case SubscriptionOutcomeKind.ignored:
        setState(() => _restoreIntent = false);
    }
  }

  Future<void> _checkAccess() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _message = null;
    });
    try {
      await _service.refresh().timeout(
        kEntitlementResolveTimeout,
        onTimeout: () {},
      );
    } finally {
      if (mounted) {
        setState(() {
          _checking = false;
          if (_service.entitlement == EntitlementState.unknown) {
            _message = 'The store hasn’t confirmed your status yet. Please try again later.';
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_openedActive) return const SubscriptionStatusScreen();
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final t = context.tokens;
        if (_confirmation != null) {
          return AyrePageScaffold(
            title: 'Plans',
            children: [
              Semantics(
                container: true,
                liveRegion: true,
                child: AyreCard(
                  featured: true,
                  notch: true,
                  child: Column(
                    children: [
                      Container(
                        width: AppShape.prominentTileSize,
                        height: AppShape.prominentTileSize,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: t.positiveSoft,
                          borderRadius: AppShape.field,
                        ),
                        child: AyreFeedbackIcon(
                          child: AyreIcon(
                            AyreGlyph.check,
                            size: 24,
                            color: t.positiveText,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.s13),
                      Text(
                        _confirmation!,
                        textAlign: TextAlign.center,
                        style: AppTypo.sectionTitle(t),
                      ),
                      if (MediaQuery.accessibleNavigationOf(context)) ...[
                        const SizedBox(height: AppSpace.s13),
                        AyreButton(
                          label: 'Done',
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        final plans = _service.plans.where((p) => p.hasBillingTerms).toList()
          ..sort((a, b) {
            // Keep calendar and fixed-day periods in separate groups.
            final months = a.billingMonths;
            final otherMonths = b.billingMonths;
            if (months != null && otherMonths != null) {
              return months.compareTo(otherMonths);
            }
            if (months != null) return -1;
            if (otherMonths != null) return 1;
            return (a.billingDays ?? 0).compareTo(b.billingDays ?? 0);
          });
        final pending = _service.entitlement == EntitlementState.pending;
        final unknown = _service.entitlement == EntitlementState.unknown;
        final operation = _service.operation;
        final busy = !_loadedOnce || _service.busy || _checking;
        final loading =
            !_loadedOnce || operation == SubscriptionOperation.loadingPlans;
        final selected = _selectedPlan(plans);
        final failure = _service.lastFailure?.kind;
        final currency =
            _choice?.currencyCode ?? widget.onboardingChoice?.currency;
        final unavailable =
            plans.isEmpty &&
            failure == SubscriptionFailureKind.storeUnavailable;
        final canChoose =
            _service.entitlement == EntitlementState.inactive &&
            plans.isNotEmpty;
        final message = _message;

        return AyrePageScaffold(
          title: 'Plans',
          children: [
            const PlanBenefits(),
            const SizedBox(height: AppSpace.lg),
            if (pending)
              const PaywallNotice(
                glyph: AyreGlyph.delayed,
                message:
                    'Your purchase is awaiting approval. Your picks will '
                    'appear on Home once the store confirms it.',
              )
            else if (unknown)
              PaywallNotice(
                glyph: AyreGlyph.delayed,
                message: _checking
                    ? 'Checking your subscription…'
                    : message ??
                          'We couldn’t confirm your subscription. Check '
                              'again or restore your purchase before subscribing.',
                actionLabel: 'Check again',
                onAction: busy ? null : _checkAccess,
              )
            else if (plans.isEmpty && loading)
              const _PlanSkeleton()
            else if (plans.isEmpty && currency != null && currency != 'INR')
              PaywallNotice(
                message: 'We couldn’t load prices for your store.',
                actionLabel: 'Check again',
                onAction: busy ? null : _loadPlans,
              )
            else if (plans.isEmpty)
              PlanPriceReference(
                message: switch (failure) {
                  SubscriptionFailureKind.storeUnavailable =>
                    'Purchases aren’t available on this device.',
                  SubscriptionFailureKind.offline =>
                    'Connect to the internet to check store prices.',
                  SubscriptionFailureKind.noProducts =>
                    'The store has no plans available right now.',
                  _ => 'We couldn’t confirm store prices.',
                },
                onRetry: busy ? null : _loadPlans,
              )
            else
              PlanOptions(
                plans: plans,
                selected: selected,
                onSelect: busy
                    ? null
                    : (plan) => setState(() {
                        _choice = plan;
                        _message = null;
                      }),
              ),

            if (message != null && !unknown && !pending) ...[
              const SizedBox(height: AppSpace.sm),
              PaywallNotice(message: message),
            ],
            if (canChoose && selected == null && !busy) ...[
              const SizedBox(height: AppSpace.sm),
              const PaywallNotice(
                message: 'Your offer changed. Review the current prices and choose a plan again.',
              ),
            ],
            if (canChoose && selected != null) ...[
              const SizedBox(height: AppSpace.md),
              BillingSummary(plan: selected),
              const SizedBox(height: AppSpace.s13),
              AyreButton(
                label: selected.purchaseLabel.replaceFirst('/', '/\u2060'),
                busy: operation == SubscriptionOperation.purchasing,
                onPressed: busy ? null : () => _purchase(selected),
              ),
            ],
            const SizedBox(height: AppSpace.sm),
            Text(
              'Weekly reports and Learn stay free.',
              style: AppTypo.hint(t),
              textAlign: TextAlign.center,
            ),
            if (!canChoose && !loading) ...[
              const SizedBox(height: AppSpace.sm),
              AyreButton(
                label: pending || unknown ? 'Done' : 'Continue for free',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
            if (!pending && !unavailable)
              PaywallTextAction(
                label: 'Restore purchases',
                busy: operation == SubscriptionOperation.restoring,
                onTap: busy ? null : _restore,
              ),
            const SizedBox(height: AppSpace.xs),
            const PaywallFooter(),
            if (widget.showSample) ...[
              const SizedBox(height: AppSpace.sectionGap),
              const PaywallSample(),
            ],
          ],
        );
      },
    );
  }
}

class _PlanSkeleton extends StatelessWidget {
  const _PlanSkeleton();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Checking store prices',
    liveRegion: true,
    child: SkeletonGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBlock(width: 142, height: 20),
          const SizedBox(height: AppSpace.sm),
          for (final term in PlanTerm.values) ...[
            if (term != PlanTerm.values.first)
              const SizedBox(height: AppSpace.s8),
            const AyreCard(
              radius: AppRadius.control,
              child: Row(
                children: [
                  SkeletonBlock(width: 22, height: 22),
                  SizedBox(width: AppSpace.sm),
                  Expanded(child: SkeletonBlock(height: 14)),
                  SizedBox(width: AppSpace.s13),
                  SkeletonBlock(width: 56, height: 14),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
