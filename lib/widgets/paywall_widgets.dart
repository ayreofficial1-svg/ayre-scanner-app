import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../onboarding/onboarding_sample_data.dart';
import '../screens/privacy_policy_screen.dart';
import '../screens/terms_screen.dart';
import '../services/subscription_models.dart';
import '../theme/app_theme.dart';
import 'ayre_components.dart';
import 'ayre_icons.dart';
import 'ayre_signals_section.dart';
import 'pressable_scale.dart';
import 'responsive.dart';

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

/// One selectable plan. Every word and number comes from the store's product
/// data; a missing field is simply left out.
class PaywallPlanTile extends StatelessWidget {
  const PaywallPlanTile({
    super.key,
    required this.plan,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.bestValue = false,
  });

  final SubscriptionPlan plan;
  final bool selected;
  final bool enabled;
  final bool bestValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final titleStyle = AppTypo.rowLabel(t);
    final priceStyle = AppTypo.value(t, fontSize: 20);
    final price = plan.renewalPrice;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final detail = [?plan.trial, ?plan.introductoryPrice].join(', then ');
    final description = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (bestValue) ...[
          const AyreChip(label: 'Best value', tone: ChipTone.brand),
          const SizedBox(height: AppSpace.xs),
        ],
        AyreText(plan.title, style: titleStyle),
        if (detail.isNotEmpty) ...[
          const SizedBox(height: 2),
          AyreText(detail, style: AppTypo.hint(t)),
        ],
      ],
    );
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: enabled,
      onTap: enabled ? onTap : null,
      label: [plan.title, if (bestValue) 'Best value', plan.offer].join(', '),
      excludeSemantics: true,
      child: AyreCard(
        onTap: enabled ? onTap : null,
        borderColor: AppTheme.transparent,
        radius: AppRadius.control,
        color: selected ? t.accentSoft : t.surface,
        child: Row(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: selected ? 1.0 : 0.0),
              duration: reduced ? Duration.zero : AppMotion.buttonPress,
              curve: AppMotion.ease,
              child: AyreIcon(AyreGlyph.check, size: 14, color: t.onAccent),
              builder: (context, progress, check) {
                final amount = reduced ? (selected ? 1.0 : 0.0) : progress;
                return Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.accent.withValues(alpha: amount),
                    border: Border.all(
                      color: Color.lerp(t.fieldBorder, t.accent, amount)!,
                      width: 1.5,
                    ),
                  ),
                  child: Transform.scale(scale: amount, child: check),
                );
              },
            ),
            const SizedBox(width: AppSpace.s13),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final priceWidth = singleLineTextWidth(context, price, priceStyle);
                  final titleWidth = singleLineTextWidth(context, plan.title, titleStyle);
                  const chip = AyreChip(label: 'Best value', tone: ChipTone.brand);
                  final room = constraints.maxWidth - priceWidth - AppSpace.s8;
                  if (room < titleWidth ||
                      (bestValue && room < chip.singleLineWidth(context))) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        description,
                        const SizedBox(height: AppSpace.xxs),
                        AyreText(price, style: priceStyle),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: description),
                      const SizedBox(width: AppSpace.s8),
                      AyreText(price, textAlign: TextAlign.end, style: priceStyle),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A line in the "what you get" list.
class PaywallBenefitRow extends StatelessWidget {
  const PaywallBenefitRow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: AyreIcon(AyreGlyph.check, size: 16, color: t.accentInk),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(child: AyreText(text, style: AppTypo.body(t))),
        ],
      ),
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

/// The auto-renewal disclosure, Terms and Privacy links, and the general
/// research line. The selected plan's price comes from the store.
class PaywallFooter extends StatelessWidget {
  const PaywallFooter({super.key, this.plan});

  final SubscriptionPlan? plan;

  String get _disclosure => switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS =>
      'Payment is charged to your Apple ID account '
          '${plan?.trial == null ? 'when you confirm the purchase' : 'after the free trial'}. '
          'The subscription renews automatically unless it is '
          'cancelled at least 24 hours before the end of the current period. '
          'Your account is charged for renewal within 24 hours before the end '
          'of the current period. You can manage or cancel it in your Apple '
          'ID account settings.',
    TargetPlatform.android when plan?.billingCycles == 1 =>
      'Payment is charged to your Google Play account. This plan is prepaid '
          'and does not renew automatically.',
    TargetPlatform.android when plan?.billingCycles != null =>
      'You’ll be charged ${plan!.billingCycles} times, once per billing period. '
          'Then the plan ends.',
    TargetPlatform.android =>
      'Payment is charged to your Google Play account. The subscription '
          'renews automatically until you cancel it. You can manage or cancel '
          'it at any time in Google Play, under Subscriptions.',
    _ =>
      'The subscription renews automatically until you cancel it. You can '
          'manage or cancel it in your store account.',
  };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final selected = plan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selected != null) ...[
          AyreText(
            '${selected.title} · ${selected.offer}',
            style: AppTypo.caption(t, color: t.textPrimary),
          ),
          const SizedBox(height: AppSpace.xs),
        ],
        if (selected != null && selected.billingCycles == null) ...[
          Text(
            defaultTargetPlatform == TargetPlatform.iOS ||
                    defaultTargetPlatform == TargetPlatform.macOS
                ? 'Renews automatically. Cancel in your store settings at least '
                    '24 hours before renewal.'
                : 'Renews automatically. Cancel anytime in your store settings '
                    'before renewal.',
            style: AppTypo.body(t),
          ),
          const SizedBox(height: AppSpace.md),
        ],
        AyreText(
          _disclosure,
          style: AppTypo.caption(t).copyWith(height: 1.55),
        ),
        const SizedBox(height: AppSpace.sm),
        Wrap(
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
        const SizedBox(height: AppSpace.sm),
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
