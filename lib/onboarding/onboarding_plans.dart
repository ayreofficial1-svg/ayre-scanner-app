import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../services/subscription_models.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/figure.dart' show formatPrice;
import '../widgets/pressable_scale.dart';
import 'onboarding_art.dart';
import 'plan_choice.dart';

/// A single comparison, even on narrow phones. Only the billing terms vary
/// among paid plans, so the feature description belongs above the group.
class OnboardingPlans extends StatelessWidget {
  const OnboardingPlans({
    super.key,
    required this.offers,
    required this.selected,
    required this.changed,
    required this.loading,
    required this.preview,
    required this.onRetry,
    required this.onSelected,
    required this.onContinue,
  });

  final Map<PlanTerm, SubscriptionPlan?> offers;
  final PlanTerm? selected;
  final bool changed;
  final bool loading;
  final bool preview;
  final VoidCallback? onRetry;
  final ValueChanged<PlanChoice?> onSelected;
  final VoidCallback? onContinue;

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
    final hasRenewal = available.any((p) => p.billingCycles == null);
    final allRenew = available.every((p) => p.billingCycles == null);
    // Avoid mixing INR list prices with a different storefront currency.
    final showListPrices = available.every((p) => p.currencyCode == 'INR');
    final missing = offers.containsValue(null);
    final free = selected == null;
    final chosen = changed ? null : offers[selected];
    final trialSelected = chosen?.trial != null;
    final hasTrial = available.any((p) => p.trial != null);
    // Group identical offers only. Otherwise each row carries its own terms.
    final sharedWeek =
        available.isNotEmpty &&
        !missing &&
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
                _Option(
                  title: 'Free',
                  detail: 'Weekly reports, lessons and calculators',
                  compact: compact,
                  checked: free,
                  onTap: () => onSelected(null),
                ),
                SizedBox(height: sectionGap),
                Semantics(
                  header: true,
                  child: Wrap(
                    spacing: AppSpace.sm,
                    runSpacing: AppSpace.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('All paid plans', style: AppTypo.sectionHeading(t)),
                      if (sharedWeek)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.highlightSoft,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.sm,
                              vertical: AppSpace.xxs,
                            ),
                            child: Text(
                              'First week free',
                              style: AppTypo.hint(
                                t,
                                color: t.highlightText,
                              ).copyWith(fontWeight: FontWeight.w800),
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
                SizedBox(height: compact ? AppSpace.s8 : AppSpace.s13),
                for (final entry in offers.entries) ...[
                  if (entry.key != PlanTerm.monthly)
                    SizedBox(height: short ? AppSpace.xxs : AppSpace.s8),
                  _paidOption(
                    entry.key,
                    entry.value,
                    compact: compact,
                    allRenew: allRenew,
                    showListPrices: showListPrices,
                    sharedWeek: sharedWeek,
                  ),
                ],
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
                        if (missing && !loading)
                          TextButton(
                            onPressed: onRetry,
                            style: TextButton.styleFrom(
                              foregroundColor: t.link,
                              minimumSize: const Size.square(AppSpace.minTarget),
                            ),
                            child: const Text('Retry'),
                          ),
                      ],
                    ),
                  ),
                if (chosen == null
                    ? hasRenewal || hasTrial
                    : chosen.billingCycles == null || trialSelected) ...[
                  SizedBox(height: compact ? AppSpace.s8 : AppSpace.sm),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _billingTerms(
                        chosen: chosen,
                        sharedWeek: sharedWeek,
                        hasTrial: hasTrial,
                        allRenew: allRenew,
                      ),
                      style: AppTypo.hint(t),
                    ),
                  ),
                ] else if (!loading && available.isEmpty && !changed)
                  Text(
                    'Eligible subscribers get a 7-day ad-free trial. '
                    'Billing starts after the trial.',
                    style: AppTypo.hint(t),
                  ),
              ],
            ),
          ),
        ),
      ],
    );

    final actions = ContentWidth(
      maxWidth: 512,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AppSpace.s8,
          gutter,
          compact ? AppSpace.s8 : AppSpace.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!changed) ...[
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
              label: changed
                  ? 'Choose a plan'
                  : free
                  ? 'Continue for free'
                  : trialSelected
                  ? 'Start free trial'
                  : 'Continue',
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );

    // Keep the button near the thumb with room to spare. At larger type
    // sizes or with introductory phases it follows the terms in the scroll.
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, viewport) => SingleChildScrollView(
          primary: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: viewport.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [comparison, actions],
            ),
          ),
        ),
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
    final saving = plan == null ? null : savingsVsMonthly(plan, offers[PlanTerm.monthly]);
    final frequency = term == PlanTerm.yearly ? 'annually' : term.frequency.toLowerCase();
    final detail = plan == null
        ? (showListPrices ? '${term.frequency} · List price' : term.frequency)
        : switch (plan.billingCycles) {
            null => allRenew ? 'Billed $frequency' : 'Auto-renews $frequency',
            1 => '${term.frequency} · Prepaid, no renewal',
            final n => '${term.frequency} · $n payments',
          };
    return _Option(
      title: term.title,
      compact: compact,
      detail: detail,
      price: plan?.price ?? (showListPrices ? _listPrice(term) : null),
      priceStatus: plan == null
          ? (loading ? 'Checking availability' : 'Plan unavailable')
          : null,
      checked: !changed && term == selected,
      onTap: plan == null || loading ? null : () => onSelected(choiceFor(term, plan)),
      saving: saving,
      phases: [
        if (!sharedWeek && plan != null && plan.trial != null)
          hasFreeWeek(plan) ? 'First week free without ads' : plan.trial!,
        ?plan?.introductoryPrice,
      ],
    );
  }

  String _billingTerms({
    required SubscriptionPlan? chosen,
    required bool sharedWeek,
    required bool hasTrial,
    required bool allRenew,
  }) {
    final apple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    final store = apple
        ? 'Apple subscriptions'
        : defaultTargetPlatform == TargetPlatform.android
        ? 'Google Play'
        : 'your store account';
    final deadline = apple ? 'at least 24 hours before' : 'before';
    final renewal = chosen != null
        ? (chosen.billingCycles == null ? 'Your plan auto-renews. ' : '')
        : (allRenew ? 'Paid plans auto-renew. ' : '');
    if (!hasTrial || (chosen != null && chosen.trial == null)) {
      final notice = hasTrial ? 'No free trial on this plan. ' : '';
      return '$notice${renewal}Cancel in $store $deadline renewal.';
    }

    final cancel = 'Cancel in $store $deadline the trial ends to avoid a charge.';
    if (chosen != null &&
        hasFreeWeek(chosen) &&
        chosen.billingCycles == null &&
        chosen.introductoryPrice == null) {
      final cadence = switch (chosen.billingMonths) {
        1 => 'a month',
        3 => 'every 3 months',
        _ => 'a year',
      };
      return 'After your 7-day ad-free trial, you’ll pay ${chosen.price} $cadence. '
          'Your plan auto-renews. $cancel';
    }
    if (sharedWeek) {
      return 'Paid plans start billing after a 7-day ad-free trial and renew '
          'automatically. $cancel';
    }
    final timing = chosen == null
        ? 'For plans with a trial, billing starts when the trial ends.'
        : 'Billing starts when your trial ends.';
    return '$timing $renewal$cancel';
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

class _Option extends StatelessWidget {
  const _Option({
    required this.title,
    required this.detail,
    required this.compact,
    required this.checked,
    required this.onTap,
    this.price,
    this.priceStatus,
    this.phases = const [],
    this.saving,
  });

  final String title;
  final String detail;
  final bool compact;
  final bool checked;
  final VoidCallback? onTap;
  final String? price;
  final String? priceStatus;
  final List<String> phases;
  final int? saving;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = onTap != null;
    final ink = enabled ? t.textPrimary : t.foregroundMuted;
    final accent = t.accentInk;
    return Semantics(
      container: true,
      checked: checked,
      inMutuallyExclusiveGroup: true,
      enabled: enabled,
      excludeSemantics: true,
      onTap: onTap,
      label: [
        title,
        ...phases,
        if (price != null) '${phases.isEmpty ? '' : 'then '}$price',
        detail,
        ?priceStatus,
        if (saving != null) 'Save $saving% compared with monthly billing',
      ].join(', '),
      child: PressableScale(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpace.s13,
            vertical: compact ? AppSpace.s8 : AppSpace.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: AppShape.field,
            color: checked ? t.accentSoft : t.surface,
            // A constant border width avoids shifting the other rows.
            border: Border.all(color: checked ? accent : t.hairline, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: checked ? t.accent : null,
                  border: Border.all(
                    color: checked
                        ? t.accent
                        : enabled
                        ? t.fieldBorder
                        : t.hairline,
                    width: 1.5,
                  ),
                ),
                child: checked
                    ? AyreIcon(
                        AyreGlyph.check,
                        color: t.onAccent,
                        size: 16,
                        strokeWidth: 2.3,
                      )
                    : null,
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpace.s8,
                      children: [
                        Text(title, style: AppTypo.sectionHeading(t, color: ink)),
                        if (price != null)
                          Text(
                            price!,
                            style: AppTypo.num(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              height: 1.2,
                              color: ink,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: compact ? 2 : AppSpace.xxs),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: AppSpace.s8,
                      children: [
                        Text(detail, style: AppTypo.hint(t)),
                        if (saving != null)
                          Text(
                            'Save $saving% vs monthly',
                            style: AppTypo.hint(
                              t,
                              color: t.positiveText,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                      ],
                    ),
                    if (phases.isNotEmpty) ...[
                      const SizedBox(height: AppSpace.xxs),
                      Text(
                        '${phases.join(', then ')}, then $price',
                        style: AppTypo.hint(t, color: accent),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
