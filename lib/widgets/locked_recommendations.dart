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
      _ when unknown => (
        'Subscription status unavailable',
        'We couldn’t confirm your plan. You can still explore the example or restore a purchase.',
      ),
      _ => (
        'Current stock picks',
        'Subscribe for the analyst’s reasoning, key prices and alerts for new or updated picks.',
      ),
    };
    final offer =
        _service.entitlement == EntitlementState.inactive && !processing
        ? _offerText(_service.suggestedPlan)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          liveRegion: pending || processing,
          child: Row(
            children: [
              AyreIcon(
                pending || processing ? AyreGlyph.delayed : AyreGlyph.lock,
                size: 18,
                color: t.accentInk,
              ),
              const SizedBox(width: AppSpace.s8),
              Expanded(
                child: AyreText(title, style: AppTypo.sectionHeading(t)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xxs),
        AyreText(message, style: AppTypo.body(t, color: t.foregroundMuted)),
        const SizedBox(height: AppSpace.s13),
        example!,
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
              label: unknown ? 'Check subscription' : 'View plans',
              onPressed: () => PaywallScreen.open(context, showSample: false),
            ),
          // Keep the action in place when the store responds.
          AppMotion.resize(
            context,
            duration: AppMotion.controlChange,
            curve: AppMotion.easeInOut,
            alignment: Alignment.topCenter,
            child: offer == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s8),
                    child: AyreText(
                      offer,
                      textAlign: TextAlign.center,
                      style: AppTypo.hint(t),
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}

// Match the plan highlighted on the next screen. A lone price without a
// billing period could make a recurring charge look like a one-time payment.
String? _offerText(SubscriptionPlan? plan) {
  if (plan == null || !plan.hasBillingTerms) return null;
  return switch (plan.billingCycles) {
    null => '${plan.offer} · Auto‑renews',
    1 => '${plan.offer} · Does not renew',
    int count when count > 1 => '${plan.offer} · $count payments',
    _ => null,
  };
}
