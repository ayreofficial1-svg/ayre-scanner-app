import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/recommendations/widgets/recommendation_heading.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_preview.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_style.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/screens/paywall_screen.dart';
import 'package:ayre_scanner/features/subscriptions/screens/subscription_status_screen.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'free_research_links.dart';

/// Only the store catalogue is requested here. The example and free links
/// don't depend on a successful store response or access to live picks.
class LockedRecommendationsSection extends StatefulWidget {
  const LockedRecommendationsSection({super.key, this.onOpenReports});

  final VoidCallback? onOpenReports;

  @override
  State<LockedRecommendationsSection> createState() =>
      _LockedRecommendationsSectionState();
}

class _LockedRecommendationsSectionState
    extends State<LockedRecommendationsSection> {
  final _service = SubscriptionService.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // A timeout can resolve to inactive without remounting this section.
      if (mounted &&
          _service.hasUser &&
          _service.plans.isEmpty &&
          _service.entitlement != EntitlementState.pending) {
        unawaited(_service.loadPlans());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
          listenable: _service,
          builder: _buildOffer,
          child: const RecommendationPreview(),
        ),
        FreeResearchLinks(onOpenReports: widget.onOpenReports),
      ],
    );
  }

  Widget _buildOffer(BuildContext context, Widget? example) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    Widget panel(List<Widget> children) => AyreCard(
      color: palette.cardFill,
      borderColor: palette.cardBorder,
      padding: RecommendationStyle.pickPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    final pending = _service.entitlement == EntitlementState.pending;
    final unknown = _service.entitlement == EntitlementState.unknown;
    void showStatus() => Navigator.of(context, rootNavigator: true).push(
      terminalRoute<void>(builder: (_) => const SubscriptionStatusScreen()),
    );
    final operation = _service.operation;
    final processing =
        operation == SubscriptionOperation.purchasing ||
        operation == SubscriptionOperation.restoring;

    if (pending || unknown || processing) {
      final (title, message) = switch (operation) {
        SubscriptionOperation.purchasing => (
          'Purchase in progress',
          'Your picks will appear here once the store confirms your purchase.',
        ),
        SubscriptionOperation.restoring => (
          'Restoring your subscription',
          'We’re checking your store account for an active plan.',
        ),
        _ when pending => (
          'Purchase pending',
          'Your picks will appear here once the store approves your purchase.',
        ),
        _ => (
          'Status unconfirmed',
          'Check your status or restore a purchase before subscribing.',
        ),
      };
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const RecommendationHeading(),
          panel([
            Semantics(
              header: true,
              liveRegion: true,
              child: Row(
                children: [
                  AyreIcon(AyreGlyph.delayed, size: 18, color: t.accentInk),
                  const SizedBox(width: AppSpace.s8),
                  Expanded(
                    child: Text(title, style: AppTypo.sectionHeading(t)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xxs),
            Text(message, style: AppTypo.body(t, color: t.foregroundMuted)),
            if (!processing) ...[
              const SizedBox(height: AppSpace.s13),
              AyreButton(
                label: 'View subscription status',
                kind: AyreButtonKind.outline,
                onPressed: showStatus,
              ),
            ],
          ]),
        ],
      );
    }

    // Show one exact monthly example, never the annual plan divided by
    // twelve. Ambiguous catalogues belong in the full comparison.
    final plans = _service.plans.where((p) => p.hasBillingTerms);
    final monthly = plans.where((p) => p.billingMonths == 1);
    final checking = operation == SubscriptionOperation.loadingPlans;
    final offer = checking || _service.statusUnconfirmed
        ? null
        : _offerText(plans.length == 1 ? plans.first : monthly.singleOrNull);
    // Wait for the store response before showing an error.
    final priceLine =
        offer ??
        switch (operation) {
          _ when _service.statusUnconfirmed => 'Status unconfirmed. Already subscribed? Check your status or restore a purchase.',
          SubscriptionOperation.loadingPlans => 'Checking store prices…',
          _ when plans.isEmpty && _service.lastFailure != null =>
            'Prices unavailable. Try again in Plans.',
          _ => null,
        };
    final offerPanel = panel([
      Semantics(
        header: true,
        child: Row(
          children: [
            AyreIcon(AyreGlyph.lock, size: 18, color: t.accentInk),
            const SizedBox(width: AppSpace.s8),
            Expanded(
              child: Text(
                'Unlock current picks',
                style: AppTypo.sectionHeading(t),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpace.xxs),
      Text(
        'See the analyst’s reasoning and get alerts for new or revised picks.',
        style: AppTypo.body(t, color: t.foregroundMuted),
      ),
      const SizedBox(height: AppSpace.s13),
      if (priceLine != null) ...[
        Semantics(
          liveRegion: true,
          child: AyreText(
            priceLine,
            textAlign: TextAlign.center,
            style: offer == null ? AppTypo.hint(t) : AppTypo.bodyStrong(t),
          ),
        ),
        const SizedBox(height: AppSpace.s8),
      ],
      if (_service.statusUnconfirmed)
        AyreButton(
          label: 'View subscription status',
          kind: AyreButtonKind.outline,
          onPressed: showStatus,
        )
      else
        AyreButton(
          label: 'View plans',
          onPressed: () => PaywallScreen.open(context),
        ),
    ]);

    // Keep the example itself interactive and independent of plan selection.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const RecommendationHeading(guide: true),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpace.s8,
          children: [
            Semantics(
              header: true,
              child: const AyreChip(
                label: 'Sample pick',
                glyph: AyreGlyph.lock,
                tone: ChipTone.attention,
                uppercase: false,
              ),
            ),
            TextButton(
              onPressed: _service.statusUnconfirmed
                  ? showStatus
                  : () => PaywallScreen.open(context),
              style: TextButton.styleFrom(
                minimumSize: const Size.square(AppSpace.minTarget),
                foregroundColor: t.link,
                textStyle: AppTypo.bodyStrong(t)
                    .copyWith(decoration: TextDecoration.underline),
              ),
              child: Text(_service.statusUnconfirmed ? 'Check status' : 'View plans'),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.s8),
        example!,
        const SizedBox(height: AppSpace.cardGap),
        offerPanel,
      ],
    );
  }
}

// Quote the full offer without implying a plan has already been selected.
String? _offerText(SubscriptionPlan? plan) {
  if (plan == null || !plan.hasBillingTerms) return null;
  return switch (plan.billingCycles) {
    null => '${plan.offer} · Auto‑renews',
    1 => '${plan.offer} · Does not renew',
    int count when count > 1 => '${plan.offer} · $count payments',
    _ => null,
  };
}
