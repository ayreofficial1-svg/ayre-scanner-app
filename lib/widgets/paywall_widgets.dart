import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../onboarding/plan_choice.dart';
import '../screens/privacy_policy_screen.dart';
import '../screens/terms_screen.dart';
import '../services/subscription_models.dart';
import '../theme/app_theme.dart';
import 'app_haptics.dart';
import 'ayre_components.dart';
import 'ayre_icons.dart';
import 'ayre_sheet.dart';
import 'busy_indicator.dart';
import 'figure.dart';
import 'plan_compare_card.dart';
import 'pressable_scale.dart';
import 'recommendation_preview.dart';
import 'recommendation_style.dart';
import 'responsive.dart';

/// A complete, optional example for people comparing plans. The sample sheet
/// keeps the chosen billing period and scroll position intact.
class PaywallIntroduction extends StatelessWidget {
  const PaywallIntroduction({super.key, required this.showSample});

  final bool showSample;

  void _preview(BuildContext context) {
    showAyreSheet<void>(
      context: context,
      builder: (sheet) => AyreSheet(
        title: 'Fictional example',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const RecommendationPreview(),
            const SizedBox(height: AppSpace.md),
            AyreButton(
              label: 'Back to plans',
              onPressed: () => Navigator.of(sheet).pop(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    return AyreCard(
      color: palette.cardFill,
      borderColor: palette.cardBorder,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpace.gutterOf(context),
        vertical: AppSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSpace.minTarget,
                height: AppSpace.minTarget,
                decoration: BoxDecoration(
                  color: t.accentSoft,
                  borderRadius: BorderRadius.circular(AppRadius.iconTile),
                ),
                alignment: Alignment.center,
                child: AyreIcon(
                  AyreGlyph.instrument,
                  size: 24,
                  color: t.accentInk,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Current stock picks',
                        style: AppTypo.cardTitle(t).copyWith(fontSize: 18),
                      ),
                    ),
                    Text(
                      'Analyst research and alerts',
                      style: AppTypo.body(t, color: t.foregroundMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            'See why each stock was picked, along with its entry, target '
            'and stop loss.',
            style: AppTypo.body(t),
          ),
          if (showSample) ...[
            const SizedBox(height: AppSpace.sm),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size.square(AppSpace.minTarget),
                alignment: AlignmentDirectional.centerStart,
                backgroundColor: t.accentSoft,
                foregroundColor: t.link,
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppShape.field,
                ),
              ),
              onPressed: () => _preview(context),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Preview a stock pick',
                      style: AppTypo.bodyStrong(t, color: t.link),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s8),
                  AyreIcon(AyreGlyph.forward, size: 18, color: t.link),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

const subscriptionRestoredMessage = 'Subscription restored';

/// What to tell the person after a restore, or null when nothing should be
/// said (cancelled, or another operation was already running).
String? restoreOutcomeMessage(SubscriptionOutcome outcome) {
  return switch (outcome.kind) {
    SubscriptionOutcomeKind.success => subscriptionRestoredMessage,
    SubscriptionOutcomeKind.nothingFound =>
      'No active subscription was found for this store account.',
    SubscriptionOutcomeKind.pending => 'Your purchase is pending approval.',
    SubscriptionOutcomeKind.failed =>
      outcome.failure?.silent == true
          ? null
          : (outcome.failure?.message ?? SubscriptionFailure.unknownMessage),
    SubscriptionOutcomeKind.cancelled ||
    SubscriptionOutcomeKind.ignored => null,
  };
}

/// The registration flow offers a detailed free/paid comparison.
class PlanBenefits extends StatelessWidget {
  const PlanBenefits({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ExpansionTile(
      title: Text('See benefits', style: AppTypo.rowLabel(t, color: t.link)),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: AppSpace.sm),
      shape: const Border(),
      collapsedShape: const Border(),
      children: const [PlanCompareCard()],
    );
  }
}

/// Display the whole charge for one billing period. Only compare plans when
/// we have a single, eligible monthly baseline in the same currency.
class PlanOptions extends StatelessWidget {
  const PlanOptions({
    super.key,
    required this.plans,
    required this.selected,
    required this.onSelect,
  });

  final List<SubscriptionPlan> plans;
  final SubscriptionPlan? selected;
  final ValueChanged<SubscriptionPlan>? onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final baseline = plans.where((p) => p.billingMonths == 1).singleOrNull;
    final allRenew = plans.every((p) => p.billingCycles == null);
    final commonTrial = plans.first.trial;
    final sharedTrial =
        allRenew &&
            plans.every(
              (p) => p.trial == commonTrial && p.introductoryPrice == null,
            )
        ? commonTrial
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpace.s8,
          runSpacing: AppSpace.xs,
          children: [
            Semantics(
              header: true,
              child: Text('Choose a plan', style: AppTypo.sectionHeading(t)),
            ),
            if (sharedTrial != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: t.accentSoft,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.sm,
                    vertical: AppSpace.xxs,
                  ),
                  child: AyreText(sharedTrial, style: AppTypo.fieldLabel(t)),
                ),
              ),
          ],
        ),
        if (allRenew) ...[
          const SizedBox(height: AppSpace.xxs),
          Text(
            sharedTrial == null
                ? 'Plans renew automatically.'
                : 'After the trial, plans auto-renew at these prices.',
            style: AppTypo.hint(t),
          ),
        ],
        const SizedBox(height: AppSpace.sm),
        PlanPriceRows(
          children: [
            for (final plan in plans)
              _PlanOption(
                plan: plan,
                selected: identical(plan, selected),
                showTrial: sharedTrial == null,
                showRenewal: !allRenew,
                showTitle: plans.any((p) => p != plan && p.period == plan.period),
                saving: savingsVsMonthly(plan, baseline),
                onTap: onSelect == null
                    ? null
                    : () {
                        if (!identical(plan, selected)) {
                          AppHaptics.selection(context);
                        }
                        onSelect!(plan);
                      },
              ),
          ],
        ),
      ],
    );
  }
}

/// The loading state, list prices and real offers use the same geometry.
class PlanPriceRows extends StatelessWidget {
  const PlanPriceRows({super.key, required this.children, this.compact = false});

  final List<Widget> children;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ClipRRect(
      borderRadius: RecommendationStyle.rowsRadius,
      child: ColoredBox(
        color: t.accentSoft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, child) in children.indexed) ...[
              if (index > 0)
                Divider(height: 1, thickness: 1, color: t.hairline),
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: compact ? 60 : RecommendationStyle.rowHeight,
                ),
                child: child,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Keep choice state and billing disclosure together across registration
/// and checkout. Reference prices have no selection or tap action.
class PlanChoiceRow extends StatelessWidget {
  const PlanChoiceRow({
    super.key,
    required this.title,
    required this.semanticsLabel,
    required this.selected,
    required this.onTap,
    this.price,
    this.detail,
    this.saving,
    this.terms,
    this.compact = false,
  }) : assert(selected != null && semanticsLabel != null);

  const PlanChoiceRow.reference({
    super.key,
    required this.title,
    required this.price,
  }) : assert(price != null),
       selected = null,
       onTap = null,
       semanticsLabel = null,
       detail = null,
       saving = null,
       terms = null,
       compact = false;

  final String title;
  final String? semanticsLabel;
  final bool? selected;
  final VoidCallback? onTap;
  final String? price;
  final String? detail;
  final String? saving;
  final String? terms;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final checked = selected;
    if (checked == null) {
      return MergeSemantics(child: _content(context, enabled: true));
    }
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: checked,
      enabled: onTap != null,
      onTap: onTap,
      label: semanticsLabel,
      excludeSemantics: true,
      child: ColoredBox(
        color: checked ? t.mast.fill : t.accentSoft,
        child: PressableScale(
          onTap: onTap,
          borderRadius: 0,
          focusColor: checked ? t.mast.ink : t.accentInk,
          insetFocusRing: true,
          scale: 1,
          child: _content(context, enabled: onTap != null),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, {required bool enabled}) {
    final t = context.tokens;
    final style = RecommendationStyle(t);
    final chosen = selected == true;
    final ink = chosen ? t.mast.ink : t.textPrimary;
    final muted = chosen ? t.mast.muted : t.foregroundMuted;
    final labelStyle = style.rowLabel.copyWith(
      color: enabled || chosen ? ink : muted,
    );
    final priceStyle = style.rowPrice.copyWith(color: ink);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: compact ? AppSpace.s8 : AppSpace.sm,
      ),
      child: Row(
        children: [
          if (selected != null) ...[
            if (chosen)
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
                child: AyreIcon(AyreGlyph.check, size: 16, color: t.mast.fill),
              )
            else
              AyreSelectionMark(
                selected: false,
                inactiveBorder: enabled
                    ? t.fieldBorder
                    : Color.lerp(t.fieldBorder, t.accentSoft, .55)!,
              ),
            const SizedBox(width: AppSpace.sm),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final label = AyreText(title, style: labelStyle);
                    final value = price;
                    if (value == null) return label;
                    final amount = AyreText(
                      value,
                      style: priceStyle,
                      textAlign: TextAlign.end,
                    );
                    final needed =
                        singleLineTextWidth(context, title, labelStyle) +
                        AppSpace.s8 +
                        singleLineTextWidth(context, value, priceStyle);
                    if (needed <= constraints.maxWidth) {
                      return Row(
                        children: [
                          Expanded(child: label),
                          const SizedBox(width: AppSpace.s8),
                          amount,
                        ],
                      );
                    }
                    // Keep the full localised store price at large text sizes.
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [label, amount],
                    );
                  },
                ),
                if (detail != null || saving != null) ...[
                  SizedBox(height: compact ? 2 : AppSpace.xxs),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.xxs,
                    children: [
                      if (detail case final text?)
                        AyreText(text, style: AppTypo.hint(t, color: muted)),
                      if (saving case final benefit?)
                        AyreText(
                          benefit,
                          style: AppTypo.fieldLabel(
                            t,
                            color: chosen ? ink : t.accentInk,
                          ),
                        ),
                    ],
                  ),
                ],
                if (terms case final details?) ...[
                  const SizedBox(height: AppSpace.xxs),
                  AyreText(details, style: AppTypo.hint(t, color: muted)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanOption extends StatelessWidget {
  const _PlanOption({
    required this.plan,
    required this.selected,
    required this.showTrial,
    required this.showRenewal,
    required this.showTitle,
    required this.saving,
    required this.onTap,
  });

  final SubscriptionPlan plan;
  final bool selected;
  final bool showTrial;
  final bool showRenewal;
  final bool showTitle;
  final int? saving;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final calendarTerm = PlanTerm.values
        .where((term) => term.months == plan.billingMonths)
        .firstOrNull;
    final duration =
        calendarTerm?.title ??
        switch (plan.period!) {
          'day' || 'week' || 'month' || 'year' => '1 ${plan.period}',
          final period => period,
        };
    final title = showTitle ? '${plan.title} · $duration' : duration;
    final cycle = switch (plan.billingCycles) {
      null => showRenewal ? 'Renews automatically' : null,
      1 => 'Prepaid · Does not renew',
      final count => '$count payments',
    };
    final showPhases =
        (showTrial && plan.trial != null) || plan.introductoryPrice != null;
    final benefit = saving == null ? null : 'Save $saving% vs monthly';
    return PlanChoiceRow(
      title: title,
      price: plan.price,
      selected: selected,
      onTap: onTap,
      saving: benefit,
      terms: showPhases || cycle != null
          ? [if (showPhases) plan.offer, ?cycle].join(' · ')
          : null,
      semanticsLabel: [
        title,
        plan.offer,
        cycle ?? 'Renews automatically',
        ?benefit,
      ].join('. '),
    );
  }
}

/// The same India list prices shown during onboarding. These rows
/// deliberately have no selection state, trial promise, or purchase callback.
class PlanPriceReference extends StatelessWidget {
  const PlanPriceReference({
    super.key,
    required this.message,
    this.onRetry,
    this.checking = false,
  });
  final bool checking;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpace.s8,
          runSpacing: AppSpace.xxs,
          children: [
            Semantics(
              header: true,
              child: Text('India list prices', style: AppTypo.sectionHeading(t)),
            ),
            Text(
              'Reference only',
              style: AppTypo.fieldLabel(t, color: t.foregroundMuted),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        PlanPriceRows(
          children: [
            for (final term in PlanTerm.values)
              PlanChoiceRow.reference(
                title: term.title,
                price: '₹${formatPrice(term.inrListPrice, decimals: 0)}',
              ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        Semantics(
          liveRegion: true,
          child: Text(message, style: AppTypo.body(t, color: t.foregroundMuted)),
        ),
        if (onRetry != null || checking) ...[
          const SizedBox(height: AppSpace.sm),
          AyreButton(
            label: 'Check store again',
            onPressed: onRetry,
            busy: checking,
          ),
        ],
      ],
    );
  }
}

/// An inline status with an optional next action and a persistent error state.
class PaywallNotice extends StatelessWidget {
  const PaywallNotice({
    super.key,
    required this.message,
    this.glyph = AyreGlyph.about,
    this.error = false,
    this.actionLabel,
    this.actionBusy = false,
    this.onAction,
  });

  final String message;
  final AyreGlyph glyph;
  final bool error;
  final String? actionLabel;
  final bool actionBusy;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      container: true,
      liveRegion: true,
      child: AyreCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: AppShape.iconTileSize,
                  height: AppShape.iconTileSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: error ? t.negativeSoft : t.surfaceRaised,
                    borderRadius: AppShape.field,
                  ),
                  child: AyreIcon(
                    glyph,
                    size: 22,
                    color: error ? t.negativeText : t.foregroundMuted,
                  ),
                ),
                const SizedBox(width: AppSpace.s13),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpace.xs),
                    child: AyreText(
                      message,
                      style: AppTypo.bodyStrong(
                        t,
                        color: error ? t.negativeText : t.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpace.s13),
              AyreButton(
                label: actionLabel!,
                busy: actionBusy,
                kind: AyreButtonKind.outline,
                expand: false,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A text-style action row (Restore purchases).
class PaywallTextAction extends StatelessWidget {
  const PaywallTextAction({
    super.key,
    required this.label,
    required this.onTap,
    this.busy = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool busy;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = onTap != null && !busy;
    final ink = enabled ? t.link : t.textDisabled;
    final style = compact
        ? AppTypo.fieldLabel(t, color: ink)
        : AppTypo.rowLabel(t, color: ink);
    return Semantics(
      button: true,
      enabled: enabled,
      label: busy ? '$label, in progress' : label,
      liveRegion: busy,
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: PressableScale(
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSpace.minTarget,
            minHeight: AppSpace.minTarget,
          ),
          child: Center(
            widthFactor: compact ? 1 : null,
            child: AyreActionContent(
              busy: busy,
              child: AyreText(
                label,
                textAlign: TextAlign.center,
                style: style.copyWith(
                  decoration: enabled ? TextDecoration.underline : null,
                  decorationColor: ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The actual charge and cancellation conditions stay beside the purchase
/// button. Never show generic renewal text when there is no purchasable plan.
class BillingSummary extends StatelessWidget {
  const BillingSummary({super.key, required this.plan});
  final SubscriptionPlan plan;

  String get _terms {
    final trial = plan.trial != null;
    final timing = trial ? 'after the trial' : 'when you confirm';
    final store = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => 'Apple',
      TargetPlatform.android => 'Google Play',
      _ => 'Your store',
    };
    final charge = '$store charges you $timing.';
    if (plan.billingCycles == 1) return '$charge Prepaid. Does not renew.';
    if (plan.billingCycles case final count?) {
      return '$charge Billing ends after $count regular payments, one per billing period.';
    }
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return '$charge Renews automatically. '
          'Cancel in Apple Account settings at least 24 hours before '
          '${trial ? 'the trial or ' : ''}the current period ends. '
          'Apple may charge up to 24 hours before renewal.';
    }
    final where = defaultTargetPlatform == TargetPlatform.android
        ? 'Google Play subscriptions'
        : 'your store settings';
    final deadline = trial ? 'the trial ends to avoid a charge' : 'renewal';
    return '$charge Your plan renews automatically. Cancel in $where before $deadline.';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AyreText(plan.offer, style: AppTypo.bodyStrong(t)),
          const SizedBox(height: AppSpace.xxs),
          AyreText(_terms, style: AppTypo.hint(t)),
        ],
      ),
    );
  }
}

class PaywallFooter extends StatelessWidget {
  const PaywallFooter({super.key, this.restore});

  /// Restore moves up next to the store status if access is uncertain.
  final Widget? restore;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HairlineDivider(),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpace.md,
          children: [
            ?restore,
            _FooterLink(
              label: 'Terms',
              onTap: () => _open(context, (_) => const TermsScreen()),
            ),
            _FooterLink(
              label: 'Privacy policy',
              onTap: () => _open(context, (_) => const PrivacyPolicyScreen()),
            ),
          ],
        ),
        const ResearchDisclosure(),
      ],
    );
  }

  void _open(BuildContext context, WidgetBuilder builder) {
    Navigator.of(context).push(terminalRoute<void>(builder: builder));
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      link: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: PressableScale(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSpace.minTarget,
            minHeight: AppSpace.minTarget,
          ),
          child: Align(
            widthFactor: 1,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: AppTypo.fieldLabel(t, color: t.link).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: t.link,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
