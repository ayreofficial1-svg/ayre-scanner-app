import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../onboarding/onboarding_sample_data.dart';
import '../onboarding/plan_choice.dart';
import '../screens/privacy_policy_screen.dart';
import '../screens/terms_screen.dart';
import '../services/subscription_models.dart';
import '../theme/app_theme.dart';
import 'ayre_components.dart';
import 'ayre_icons.dart';
import 'ayre_signals_section.dart';
import 'figure.dart';
import 'pressable_scale.dart';

class PaywallSample extends StatelessWidget {
  const PaywallSample({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // The card supplies the same warning to screen readers.
      ExcludeSemantics(
        child: Text(
          'Sample, not a real recommendation',
          style: AppTypo.bodyStrong(context.tokens),
        ),
      ),
      const SizedBox(height: AppSpace.s8),
      const RecommendationCard.sample(
        signal: OnboardingSamples.recommendation,
        showReason: true,
      ),
    ],
  );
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

/// Every duration unlocks the same research. Explain it once above the prices.
class PlanBenefits extends StatelessWidget {
  const PlanBenefits({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final mast = t.mastHome;
    return AyreCard(
      notch: true,
      color: mast.fill,
      borderColor: mast.fill,
      padding: const EdgeInsets.all(AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Current stock picks',
              style: AppTypo.sectionTitle(t, color: mast.ink),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          for (final (icon, label) in const [
            (AyreGlyph.target, 'Entry, target and stop loss prices'),
            (AyreGlyph.insights, 'Why the analyst chose each stock'),
            (AyreGlyph.bell, 'Alerts for new picks and updates'),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.xxs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AyreIcon(icon, size: 18, color: mast.muted),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Text(label, style: AppTypo.body(t, color: mast.ink)),
                  ),
                ],
              ),
            ),
        ],
      ),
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
    final monthly = plans.where((p) => p.billingMonths == 1);
    final baseline = monthly.length == 1 ? monthly.first : null;
    final commonTrial = plans.first.trial;
    final sharedTrial =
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
              AyreChip(label: sharedTrial, tone: ChipTone.success),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        for (final plan in plans) ...[
          if (plan != plans.first) const SizedBox(height: AppSpace.s8),
          _PlanOption(
            plan: plan,
            selected: plan.selectionId == selected?.selectionId,
            showTrial: sharedTrial == null,
            showTitle: plans.any((p) => p != plan && p.period == plan.period),
            saving: savingsVsMonthly(plan, baseline),
            onTap: onSelect == null ? null : () => onSelect!(plan),
          ),
        ],
      ],
    );
  }
}

class _PlanOption extends StatelessWidget {
  const _PlanOption({
    required this.plan,
    required this.selected,
    required this.showTrial,
    required this.showTitle,
    required this.saving,
    required this.onTap,
  });

  final SubscriptionPlan plan;
  final bool selected;
  final bool showTrial;
  final bool showTitle;
  final int? saving;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final duration = switch (plan.period!) {
      'day' || 'week' || 'month' || 'year' => '1 ${plan.period}',
      final period => period,
    };
    final title = showTitle ? '${plan.title} · $duration' : duration;
    final cycle = switch (plan.billingCycles) {
      null => null,
      1 => 'Prepaid · Does not renew',
      final count => '$count payments',
    };
    final phases = [if (showTrial) ?plan.trial, ?plan.introductoryPrice];
    final benefit = saving == null ? null : 'Save $saving% vs monthly';
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: onTap != null,
      onTap: onTap,
      label: [
        plan.title,
        plan.offer,
        cycle ?? 'Renews automatically',
        ?benefit,
      ].join('. '),
      excludeSemantics: true,
      child: AyreCard(
        onTap: onTap,
        color: selected ? t.accentSoft : t.surface,
        borderColor: selected ? t.accentInk : t.hairline,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.s13,
        ),
        radius: AppRadius.control,
        child: Row(
          children: [
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppMotion.controlChange,
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? t.accent : AppTheme.transparent,
                border: Border.all(
                  color: selected ? t.accent : t.foregroundMuted,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? AyreIcon(AyreGlyph.check, size: 14, color: t.onAccent)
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
                    runSpacing: AppSpace.xxs,
                    children: [
                      AyreText(title, style: AppTypo.rowLabel(t)),
                      AyreText(plan.price, style: AppTypo.levelPrice(t)),
                    ],
                  ),
                  if (benefit != null)
                    AyreText(
                      benefit,
                      style: AppTypo.hint(
                        t,
                        color: t.positiveText,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  if (phases.isNotEmpty || cycle != null)
                    AyreText(
                      [
                        if (phases.isNotEmpty)
                          '${phases.join(', then ')}, then ${plan.renewalPrice}',
                        ?cycle,
                      ].join(' · '),
                      style: AppTypo.hint(t),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The same India list prices shown during onboarding. These rows
/// deliberately have no selection state, trial promise, or purchase callback.
class PlanPriceReference extends StatelessWidget {
  const PlanPriceReference({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('List prices in India', style: AppTypo.sectionHeading(t)),
        ),
        const SizedBox(height: AppSpace.s8),
        AyreCard(
          radius: AppRadius.control,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.xxs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final term in PlanTerm.values) ...[
                if (term != PlanTerm.values.first) const HairlineDivider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                  child: MergeSemantics(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpace.s8,
                      children: [
                        AyreText(switch (term) {
                          PlanTerm.monthly => '1 month',
                          PlanTerm.quarterly => '3 months',
                          PlanTerm.yearly => '1 year',
                        }, style: AppTypo.rowLabel(t)),
                        AyreText(
                          '₹${formatPrice(term.inrListPrice, decimals: 0)}',
                          style: AppTypo.levelPrice(t),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        Semantics(
          liveRegion: true,
          child: Text(
            '$message These prices are for reference only.',
            style: AppTypo.hint(t),
          ),
        ),
        if (onRetry != null)
          PaywallTextAction(label: 'Check store again', onTap: onRetry),
      ],
    );
  }
}

/// A calm inline message with an optional single action. Never red.
class PaywallNotice extends StatelessWidget {
  const PaywallNotice({
    super.key,
    required this.message,
    this.glyph = AyreGlyph.about,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final AyreGlyph glyph;
  final String? actionLabel;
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
                    color: t.surfaceRaised,
                    borderRadius: AppShape.field,
                  ),
                  child: AyreIcon(glyph, size: 22, color: t.foregroundMuted),
                ),
                const SizedBox(width: AppSpace.s13),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpace.xs),
                    child: AyreText(message, style: AppTypo.bodyStrong(t)),
                  ),
                ),
              ],
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpace.s13),
              AyreButton(
                label: actionLabel!,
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
  });

  final String label;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = onTap != null && !busy;
    return Semantics(
      button: true,
      enabled: enabled,
      label: busy ? '$label, in progress' : label,
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: PressableScale(
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
          child: Center(
            child: AyreText(
              busy ? '$label…' : label,
              textAlign: TextAlign.center,
              style: AppTypo.rowLabel(
                t,
                color: enabled ? t.link : t.textDisabled,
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
      return 'Your Apple ID is charged $timing. Renews automatically. '
          'Cancel in Apple ID settings at least 24 hours before '
          '${trial ? 'the trial or ' : ''}the current period ends. '
          'Apple charges for renewal during the last 24 hours.';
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
  const PaywallFooter({super.key});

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
            child: Text(label, style: AppTypo.rowLabel(t, color: t.link)),
          ),
        ),
      ),
    );
  }
}
