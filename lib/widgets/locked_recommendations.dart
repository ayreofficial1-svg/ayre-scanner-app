import 'dart:async';

import 'package:flutter/material.dart';

import '../screens/paywall_screen.dart';
import '../screens/subscription_status_screen.dart';
import '../services/subscription_models.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import 'ayre_components.dart';
import 'ayre_icons.dart';
import 'free_research_links.dart';
import 'recommendation_heading.dart';
import 'recommendation_preview.dart';
import 'recommendation_style.dart';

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
    final palette = RecommendationStyle(context.tokens);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const RecommendationHeading(),
        AyreCard(
          color: palette.subscriptionFill,
          borderColor: palette.subscriptionBorder,
          featured: true,
          notch: true,
          padding: const EdgeInsets.all(AppSpace.md),
          child: ListenableBuilder(
            listenable: _service,
            builder: _buildOffer,
            child: const RecommendationPreview(),
          ),
        ),
        FreeResearchLinks(onOpenReports: widget.onOpenReports),
      ],
    );
  }

  Widget _buildOffer(BuildContext context, Widget? example) {
    final t = context.tokens;
    final pending = _service.entitlement == EntitlementState.pending;
    final unknown = _service.entitlement == EntitlementState.unknown;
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
          'Subscription status unavailable',
          'Check your status or restore a purchase before subscribing.',
        ),
      };
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            liveRegion: true,
            child: Row(
              children: [
                AyreIcon(AyreGlyph.delayed, size: 18, color: t.accentInk),
                const SizedBox(width: AppSpace.s8),
                Expanded(child: Text(title, style: AppTypo.sectionHeading(t))),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xxs),
          Text(message, style: AppTypo.body(t, color: t.foregroundMuted)),
          if (!processing) ...[
            const SizedBox(height: AppSpace.s13),
            if (pending)
              AyreButton(
                label: 'View subscription status',
                kind: AyreButtonKind.outline,
                onPressed: () => Navigator.of(context, rootNavigator: true).push(
                  terminalRoute<void>(
                    builder: (_) => const SubscriptionStatusScreen(),
                  ),
                ),
              )
            else
              AyreButton(
                label: 'Check subscription',
                onPressed: () => PaywallScreen.open(context),
              ),
          ],
        ],
      );
    }

    // Show one exact monthly example, never the annual plan divided by
    // twelve. Ambiguous catalogues belong in the full comparison.
    final plans = _service.plans.where((p) => p.hasBillingTerms);
    final monthly = plans.where((p) => p.billingMonths == 1);
    final offer = _service.statusUnconfirmed
        ? 'Already subscribed? Restore in Plans.'
        : operation == SubscriptionOperation.loadingPlans
        ? null
        : _offerText(plans.length == 1 ? plans.first : monthly.singleOrNull);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        example!,
        const SizedBox(height: AppSpace.md),
        Semantics(
          header: true,
          child: Text('Get current stock picks', style: AppTypo.cardTitle(t)),
        ),
        const SizedBox(height: AppSpace.xxs),
        Text(
          'Read the analyst’s reasoning and turn on alerts for new or revised picks.',
          style: AppTypo.body(t, color: t.foregroundMuted),
        ),
        const SizedBox(height: AppSpace.md),
        AyreButton(
          label: 'View plans',
          onPressed: () => PaywallScreen.open(context),
        ),
        if (offer != null) ...[
          const SizedBox(height: AppSpace.s8),
          AyreText(offer, textAlign: TextAlign.center, style: AppTypo.hint(t)),
        ],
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
