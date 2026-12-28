import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/subscriptions/models/plan_choice.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_config.dart'
    show kEntitlementResolveTimeout;
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
import 'package:ayre_scanner/features/subscriptions/widgets/paywall_widgets.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'subscription_status_screen.dart';

/// Show what the subscription adds, then compare the store's billing periods.
/// Opened on the root navigator so Back returns to the original screen.
///
/// Someone who is already subscribed sees the status screen instead.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key, this.onboardingChoice});

  /// Home refreshed the catalogue. Only matching terms may be selected.
  final PlanChoice? onboardingChoice;

  /// Opens the paywall above everything, including the dock.
  static Future<void> open(
    BuildContext context, {
    PlanChoice? onboardingChoice,
  }) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      terminalRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PaywallScreen(onboardingChoice: onboardingChoice),
      ),
    );
  }

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  final SubscriptionService _service = SubscriptionService.instance;
  final _checkoutKey = GlobalKey();

  SubscriptionPlan? _choice;
  bool _openedActive = false;
  bool _loadedOnce = false;
  bool _restoreIntent = false;
  bool _purchaseIntent = false;
  bool _retryPurchase = false;
  bool _retryRestore = false;
  bool _offerChanged = false;
  String? _confirmation;
  bool _checking = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadedOnce =
        widget.onboardingChoice != null &&
        _service.plans.any((plan) => plan.hasBillingTerms);
    _offerChanged =
        _loadedOnce &&
        matchChoice(_service.plans, widget.onboardingChoice!) == null;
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
    } else if (!_service.busy &&
        !_offerChanged &&
        _service.plans.any((plan) => plan.hasBillingTerms) &&
        (_choice != null || widget.onboardingChoice != null) &&
        _selectedPlan(_service.plans) == null) {
      setState(() {
        _offerChanged = true;
        _retryPurchase = false;
      });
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
    if (plans.isEmpty || _offerChanged) return null;
    final choice = _choice;
    if (choice != null) {
      // Always purchase the fresh store object. A changed price, trial or
      // payment schedule must be explicitly accepted by selecting again.
      return plans
          .where(
            (p) =>
                p.hasBillingTerms &&
                p.selectionId == choice.selectionId &&
                p.billingMonths == choice.billingMonths &&
                p.billingDays == choice.billingDays &&
                p.offer == choice.offer &&
                p.currencyCode == choice.currencyCode &&
                p.billingCycles == choice.billingCycles,
          )
          .firstOrNull;
    }
    final requested = widget.onboardingChoice;
    return requested == null ? null : matchChoice(plans, requested);
  }

  void _selectPlan(SubscriptionPlan plan) {
    setState(() {
      _choice = plan;
      _message = null;
      _offerChanged = false;
      _retryPurchase = false;
      _retryRestore = false;
    });

    // On a short phone, reveal the newly inserted terms and button together.
    // Keep the reader's position if the block is already visible or too tall.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final checkout = _checkoutKey.currentContext;
      if (!mounted || checkout == null || !identical(_choice, plan)) return;
      final scroll = Scrollable.maybeOf(checkout)?.position;
      if (scroll == null ||
          scroll.isScrollingNotifier.value ||
          MediaQuery.accessibleNavigationOf(checkout) ||
          (checkout.size?.height ?? 0) >= scroll.viewportDimension) {
        return;
      }
      Scrollable.ensureVisible(
        checkout,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: MediaQuery.disableAnimationsOf(checkout)
            ? Duration.zero
            : AppMotion.controlChange,
        curve: AppMotion.ease,
      );
    });
  }

  String _purchaseAction(SubscriptionPlan plan) {
    final label = plan.billingCycles == 1 && plan.trial == null
        ? 'Buy prepaid plan · ${plan.introductoryPrice ?? plan.price}'
        : plan.purchaseLabel;
    final action = label.replaceFirst('/', '/\u2060');
    return _retryPurchase ? 'Retry · $action' : action;
  }

  Future<void> _purchase(SubscriptionPlan plan) async {
    // A tap on an old frame must never buy a replacement offer.
    if (!identical(_selectedPlan(_service.plans), plan) ||
        _checking ||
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
      _retryPurchase = false;
      _retryRestore = false;
    });
    final outcome = await _service.purchase(plan);
    _purchaseIntent = false;
    if (!mounted || _confirmation != null) return;
    if (outcome.kind == SubscriptionOutcomeKind.failed &&
        outcome.failure?.silent != true) {
      AppHaptics.error(context);
      setState(() {
        _retryPurchase = true;
        _message =
            outcome.failure?.message ?? SubscriptionFailure.unknownMessage;
      });
    }
  }

  Future<void> _restore() async {
    if (_service.busy || _checking) return;
    setState(() {
      _message = null;
      _restoreIntent = true;
      _retryRestore = false;
      _retryPurchase = false;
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
            _retryRestore = true;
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
    if (_checking || _service.busy) return;
    setState(() {
      _checking = true;
      _message = null;
      _retryRestore = false;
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
          if (_service.statusUnconfirmed) {
            _message = 'The store hasn’t confirmed your status yet. Please try again later.';
          } else if (_service.entitlement == EntitlementState.pending) {
            _message = 'Still waiting for your store to approve this purchase.';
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
        final canChoose =
            _service.entitlement == EntitlementState.inactive &&
            plans.isNotEmpty;
        final message = _message;
        final restoreFirst = _service.statusUnconfirmed || _retryRestore;
        final restore = PaywallTextAction(
          label: _retryRestore ? 'Retry restore' : 'Restore purchases',
          busy: operation == SubscriptionOperation.restoring,
          onTap: busy ? null : _restore,
          compact: true,
        );

        return AyrePageScaffold(
          title: pending
              ? 'Purchase pending'
              : unknown
              ? 'Check subscription'
              : _offerChanged
              ? 'Offer changed'
              : _retryPurchase
              ? 'Purchase failed'
              : 'Investee plans',
          children: [
            if (!pending && !unknown) ...[
              PaywallIntroduction(showSample: widget.onboardingChoice == null),
              const SizedBox(height: AppSpace.sectionGap),
            ],
            if (pending)
              PaywallNotice(
                glyph: AyreGlyph.delayed,
                message: _checking
                    ? 'Checking your purchase…'
                    : message ??
                          'Your picks will appear on Home once the store '
                              'confirms your purchase.',
                actionLabel: 'Check status',
                actionBusy: _checking,
                onAction: busy ? null : _checkAccess,
              )
            else if (unknown)
              PaywallNotice(
                glyph: AyreGlyph.delayed,
                message: _checking || (loading && message == null)
                    ? 'Checking your subscription…'
                    : message ??
                          'We couldn’t confirm your subscription. Check '
                              'again or restore your purchase before subscribing.',
                actionLabel: 'Check status',
                actionBusy: _checking,
                onAction: busy ? null : _checkAccess,
              )
            else if (plans.isEmpty && !_loadedOnce)
              const _PlanSkeleton()
            else if (plans.isEmpty && currency != null && currency != 'INR')
              PaywallNotice(
                message: loading
                    ? 'Checking store prices…'
                    : 'We couldn’t load prices for your store.',
                actionLabel: 'Retry',
                actionBusy: loading,
                onAction: busy ? null : _loadPlans,
              )
            else if (plans.isEmpty)
              PlanPriceReference(
                checking: loading,
                message: loading
                    ? 'Checking store prices…'
                    : switch (failure) {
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
                onSelect: busy ? null : _selectPlan,
              ),

            if (canChoose && loading) ...[
              const SizedBox(height: AppSpace.sm),
              Semantics(
                liveRegion: true,
                child: Text('Checking store prices…', style: AppTypo.hint(t)),
              ),
            ],
            if (message != null && !unknown && !pending) ...[
              const SizedBox(height: AppSpace.sm),
              PaywallNotice(
                message: message,
                error: _retryPurchase || _retryRestore,
              ),
            ],
            if (canChoose && _offerChanged && !busy) ...[
              const SizedBox(height: AppSpace.sm),
              const PaywallNotice(
                message: 'Your offer changed. Review the current prices '
                    'and choose a plan again.',
              ),
            ],
            if (restoreFirst || (canChoose && selected != null))
              Column(
                key: _checkoutKey,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (restoreFirst)
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpace.s8,
                      children: [
                        if (!unknown && message == null)
                          Text('Already subscribed?', style: AppTypo.hint(t)),
                        restore,
                      ],
                    ),
                  if (canChoose && selected != null) ...[
                    SizedBox(height: restoreFirst ? AppSpace.xxs : AppSpace.md),
                    BillingSummary(plan: selected),
                    const SizedBox(height: AppSpace.s13),
                    AyreButton(
                      label: _purchaseAction(selected),
                      busy: operation == SubscriptionOperation.purchasing,
                      onPressed: busy ? null : () => _purchase(selected),
                    ),
                    const SizedBox(height: AppSpace.s8),
                  ],
                ],
              ),
            PaywallTextAction(
              label: 'Continue for free',
              onTap: () => Navigator.of(context).maybePop(),
            ),
            Text(
              'Weekly reports and Learn stay free.',
              style: AppTypo.hint(t),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.md),
            PaywallFooter(restore: restoreFirst ? null : restore),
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
          PlanPriceRows(
            children: [
              for (final _ in PlanTerm.values)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpace.md),
                  child: Row(
                    children: [
                      SkeletonBlock(width: 22, height: 22),
                      SizedBox(width: AppSpace.sm),
                      Expanded(child: SkeletonBlock(height: 16)),
                      SizedBox(width: AppSpace.s13),
                      SkeletonBlock(width: 72, height: 22),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
