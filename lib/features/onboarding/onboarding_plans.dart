import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/subscriptions/models/plan_choice.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/widgets/paywall_widgets.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/busy_indicator.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart' show formatPrice;
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'onboarding_art.dart';

/// A single comparison, even on narrow phones. Only the billing terms vary
/// among paid plans. Extra benefit details follow the price comparison.
class OnboardingPlans extends StatelessWidget {
  const OnboardingPlans({
    super.key,
    this.summaryKey,
    required this.offers,
    required this.selected,
    required this.changed,
    required this.loading,
    required this.preview,
    required this.onRetry,
    required this.onSelected,
    required this.onContinue,
    required this.onContinueFree,
    this.onRestore,
  });

  final Key? summaryKey;
  final Map<PlanTerm, SubscriptionPlan?> offers;
  final PlanTerm? selected;
  final bool changed;
  final bool loading;
  final bool preview;
  final VoidCallback? onRetry;
  final ValueChanged<PlanChoice?> onSelected;
  final VoidCallback? onContinue;
  final VoidCallback onContinueFree;
  final VoidCallback? onRestore;

  static String _listPrice(PlanTerm term) =>
      '₹${formatPrice(term.inrListPrice, decimals: 0)}';

  /// Support can preview each selection without loading store products.
  static final previewPlans = [
    for (final term in PlanTerm.values)
      SubscriptionPlan(
        productId: 'preview-${term.name}',
        title: term.title,
        price: _listPrice(term),
        rawPrice: term.inrListPrice.toDouble(),
        currencyCode: 'INR',
        billingMonths: term.months,
        trial: '7-day free trial',
        period: switch (term) {
          PlanTerm.monthly => 'month',
          PlanTerm.quarterly => '3 months',
          PlanTerm.yearly => 'year',
        },
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final gutter = AppSpace.gutterOf(context);
    final available = offers.values.whereType<SubscriptionPlan>();
    final missing = offers.containsValue(null);
    final allRenew = available.isNotEmpty &&
        !missing &&
        available.every((p) => p.billingCycles == null);
    // Avoid mixing INR list prices with a different storefront currency.
    final showListPrices = available.every((p) => p.currencyCode == 'INR');
    final free = selected == null;
    final chosen = changed ? null : offers[selected];
    final trialSelected = chosen?.trial != null;
    final hasTrial = available.any((p) => p.trial != null);
    // Group identical offers only. Otherwise each row carries its own terms.
    final sharedWeek =
        allRenew &&
        available.every((p) => hasFreeWeek(p) && p.introductoryPrice == null);
    final compact =
        MediaQuery.sizeOf(context).height < (hasTrial ? 820 : 780) ||
        MediaQuery.textScalerOf(context).scale(16) > 17;
    final short = MediaQuery.sizeOf(context).height < 680;
    final sectionGap = short
        ? AppSpace.s8
        : compact
        ? AppSpace.sm
        : AppSpace.lg;

    final comparison = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PlanHeader(preview: preview, short: short),
        ContentWidth(
          maxWidth: 512,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              sectionGap,
              gutter,
              compact ? 0 : AppSpace.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PlanPriceRows(
                  choices: true,
                  compact: compact,
                  children: [
                    PlanChoiceRow(
                      title: 'Free',
                      detail: 'Weekly reports, lessons and calculators',
                      semanticsLabel:
                          'Free, weekly reports, lessons and calculators',
                      compact: compact,
                      selected: free,
                      onTap: () => onSelected(null),
                    ),
                  ],
                ),
                SizedBox(height: sectionGap),
                Semantics(
                  header: true,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('All paid plans', style: AppTypo.sectionHeading(t)),
                      if (sharedWeek)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.highlightSoft,
                            borderRadius: BorderRadius.circular(AppRadius.control),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.sm,
                              vertical: AppSpace.xxs,
                            ),
                            child: Text(
                              '7-day free trial',
                              style: AppTypo.fieldLabel(t, color: t.highlightText),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  'Everything in Free, plus current stock picks, '
                  'the analyst’s reasoning and alerts.',
                  style: AppTypo.subtitle(t),
                ),
                if (allRenew) ...[
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    sharedWeek
                        ? 'After the trial, plans auto-renew at these prices.'
                        : 'Plans renew automatically.',
                    style: AppTypo.hint(t),
                  ),
                ],
                SizedBox(height: compact ? AppSpace.s8 : AppSpace.s13),
                PlanPriceRows(
                  choices: true,
                  compact: compact,
                  children: [
                    for (final entry in offers.entries)
                      _paidOption(
                        entry.key,
                        entry.value,
                        compact: compact,
                        allRenew: allRenew,
                        showListPrices: showListPrices,
                        sharedWeek: sharedWeek,
                      ),
                  ],
                ),
                if (changed || loading || missing)
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                            child: Text(
                              loading
                                  ? 'Checking store prices…'
                                  : changed
                                  ? 'Your offer changed. Choose a plan again.'
                                  : available.isEmpty
                                  ? 'Paid plans are unavailable. You can join for free.'
                                  : 'Some paid plans are unavailable.',
                              style: AppTypo.hint(t),
                            ),
                          ),
                        ),
                        if (missing && onRetry != null)
                          TextButton(
                            onPressed: loading ? null : onRetry,
                            style: TextButton.styleFrom(
                              foregroundColor: t.link,
                              minimumSize: const Size.square(AppSpace.minTarget),
                            ),
                            child: AyreActionContent(
                              busy: loading,
                              child: const Text('Retry'),
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpace.s8),
                const PlanBenefits(),
              ],
            ),
          ),
        ),
      ],
    );

    final next = ContentWidth(
      maxWidth: 512,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter, vertical: AppSpace.s8),
        child: Column(
          key: summaryKey,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (chosen != null && !loading) ...[
              BillingSummary(plan: chosen),
              const SizedBox(height: AppSpace.sm),
            ],
            if (free || (chosen != null && !loading)) ...[
              Text(
                free
                    ? 'Next, create your account. No payment needed.'
                    : trialSelected
                    ? 'Sign up, then confirm your trial in the store.'
                    : 'Create an account, then confirm in the store.',
                style: AppTypo.hint(t),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: compact ? AppSpace.s8 : AppSpace.sm),
            ],
            AyreButton(
              label: changed || (!free && chosen == null)
                  ? 'Choose a plan'
                  : free
                  ? 'Continue for free'
                  : trialSelected
                  ? 'Continue to registration'
                  : 'Continue',
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
    final alternatives = ContentWidth(
      maxWidth: 512,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          gutter,
          0,
          gutter,
          compact ? AppSpace.s8 : AppSpace.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!free)
              PaywallTextAction(
                label: 'Continue for free',
                onTap: () {
                  onSelected(null);
                  onContinueFree();
                },
              ),
            if (onRestore != null)
              PaywallTextAction(label: 'Restore purchases', onTap: onRestore),
            if (onRestore != null)
              Text(
                'Sign in first to restore a purchase from your store account.',
                style: AppTypo.hint(t),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );

    // Make the default Free route visible immediately. A paid action always
    // follows its full billing terms, which the parent reveals on selection.
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, viewport) {
          final pinFree = free &&
              !preview &&
              viewport.maxHeight >= 400 &&
              MediaQuery.textScalerOf(context).scale(16) <= 21;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      comparison,
                      if (!pinFree) next,
                      alternatives,
                    ],
                  ),
                ),
              ),
              if (pinFree) ...[const HairlineDivider(), next],
            ],
          );
        },
      ),
    );
  }

  Widget _paidOption(
    PlanTerm term,
    SubscriptionPlan? plan, {
    required bool compact,
    required bool allRenew,
    required bool showListPrices,
    required bool sharedWeek,
  }) {
    final saving = plan == null
        ? null
        : savingsVsMonthly(plan, offers[PlanTerm.monthly]);
    final frequency = term == PlanTerm.yearly
        ? 'annually'
        : term.frequency.toLowerCase();
    final detail = plan == null
        ? (showListPrices ? '${term.frequency} · List price' : term.frequency)
        : switch (plan.billingCycles) {
            null => allRenew ? 'Billed $frequency' : 'Auto-renews $frequency',
            1 => '${term.frequency} · Prepaid, no renewal',
            final n => '${term.frequency} · $n payments',
          };
    final price = plan?.price ?? (showListPrices ? _listPrice(term) : null);
    final status = plan == null
        ? (loading ? 'Checking availability' : 'Plan unavailable')
        : null;
    final phases = [
      if (!sharedWeek && plan != null && plan.trial != null)
        hasFreeWeek(plan) ? '7-day free trial' : plan.trial!,
      ?plan?.introductoryPrice,
    ];
    return PlanChoiceRow(
      title: term.title,
      compact: compact,
      detail: detail,
      price: price,
      terms: phases.isEmpty ? status : '${phases.join(', then ')}, then $price',
      selected: !changed && term == selected && plan != null,
      onTap: plan == null || loading
          ? null
          : () => onSelected(choiceFor(term, plan)),
      saving: saving == null ? null : 'Save $saving% vs monthly',
      semanticsLabel: [
        term.title,
        ...phases,
        if (price != null) '${phases.isEmpty ? '' : 'then '}$price',
        detail,
        ?status,
        if (saving != null) 'Save $saving% compared with monthly billing',
      ].join(', '),
    );
  }
}

class _PlanHeader extends StatelessWidget {
  const _PlanHeader({required this.preview, required this.short});

  final bool preview;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final gutter = AppSpace.gutterOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final compact =
        short || MediaQuery.textScalerOf(context).scale(16) > 19 || width < 330;
    return ColoredBox(
      color: t.mast.fill,
      child: ContentWidth(
        maxWidth: 512,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            gutter,
            short ? 0 : AppSpace.s8,
            gutter,
            short ? AppSpace.s8 : AppSpace.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (preview) ...[
                      Text('PREVIEW', style: AppTypo.label(t, color: t.mast.muted)),
                      const SizedBox(height: AppSpace.xxs),
                    ],
                    Semantics(
                      header: true,
                      child: Text(
                        'Choose your plan',
                        style: AppTypo.pageTitle(
                          t,
                          color: t.mast.ink,
                        ).copyWith(fontSize: (width * .077).clamp(25.0, 34.0).toDouble()),
                      ),
                    ),
                  ],
                ),
              ),
              if (!compact) ...[
                const SizedBox(width: AppSpace.xs),
                SizedBox(
                  width: (width * .21).clamp(66.0, 98.0).toDouble(),
                  child: const AspectRatio(
                    aspectRatio: 210 / 158,
                    child: PlanIllustration(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
