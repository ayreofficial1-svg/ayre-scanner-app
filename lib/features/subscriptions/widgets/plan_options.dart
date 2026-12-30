part of 'paywall_widgets.dart';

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
                  color: t.highlightSoft,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.sm,
                    vertical: AppSpace.xxs,
                  ),
                  child: AyreText(
                    sharedTrial,
                    style: AppTypo.fieldLabel(t, color: t.highlightText),
                  ),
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
          choices: true,
          children: [
            for (final plan in plans)
              _PlanOption(
                plan: plan,
                selected: identical(plan, selected),
                showTrial: sharedTrial == null,
                showRenewal: !allRenew,
                showTitle: plans.any(
                  (p) => p != plan && p.period == plan.period,
                ),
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
  const PlanPriceRows({
    super.key,
    required this.children,
    this.compact = false,
    this.choices = false,
  });

  final List<Widget> children;
  final bool choices;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (choices) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              SizedBox(height: compact ? AppSpace.s8 : AppSpace.sm),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: compact ? 60 : RecommendationStyle.rowHeight,
              ),
              child: child,
            ),
          ],
        ],
      );
    }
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
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: checked ? t.accentSoft : t.surface,
          borderRadius: AppShape.card,
          border: Border.all(
            color: checked ? t.accent : t.hairline,
            width: checked ? 2 : 1,
          ),
        ),
        child: PressableScale(
          onTap: onTap,
          borderRadius: AppRadius.control,
          focusColor: t.accentInk,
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
    final ink = chosen ? t.accentInk : t.textPrimary;
    final muted = t.foregroundMuted;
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
                decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle),
                child: AyreIcon(AyreGlyph.check, size: 16, color: t.onAccent),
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
                          style: AppTypo.fieldLabel(t, color: t.positiveText),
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
      detail: plan.billingCycles != null
          ? null
          : switch (calendarTerm) {
              PlanTerm.monthly => 'Billed monthly',
              PlanTerm.quarterly => 'Billed quarterly',
              PlanTerm.yearly => 'Billed annually',
              null => null,
            },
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
        Semantics(
          liveRegion: true,
          child: AyreCard(
            color: t.neutralSoft,
            radius: AppRadius.control,
            padding: const EdgeInsets.all(AppSpace.s13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AyreIcon(AyreGlyph.about, color: t.neutralText),
                const SizedBox(width: AppSpace.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!checking) ...[
                        Text(
                          'Store prices unavailable',
                          style: AppTypo.bodyStrong(t, color: t.neutralText),
                        ),
                        const SizedBox(height: AppSpace.xxs),
                      ],
                      Text(message, style: AppTypo.body(t, color: t.neutralText)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (onRetry != null || checking) ...[
          const SizedBox(height: AppSpace.sm),
          AyreButton(
            label: 'Check store again',
            glyph: AyreGlyph.refresh,
            onPressed: onRetry,
            busy: checking,
          ),
        ],
        const SizedBox(height: AppSpace.sectionGap),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpace.s8,
          runSpacing: AppSpace.xxs,
          children: [
            Semantics(
              header: true,
              child: Text(
                'India list prices',
                style: AppTypo.sectionHeading(t),
              ),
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
      ],
    );
  }
}
