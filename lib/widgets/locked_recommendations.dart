import 'package:flutter/material.dart';

import '../learning/contextual_learning.dart';
import '../screens/paywall_screen.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import 'ayre_components.dart';
import 'paywall_widgets.dart';
import 'plan_compare_card.dart';
import 'recommendation_heading.dart';
import 'recommendation_style.dart';

/// The locked state requests only the store catalogue. Its sample never
/// mounts a live recommendation section or reads the market data cache.
class LockedRecommendationsSection extends StatefulWidget {
  const LockedRecommendationsSection({super.key});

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
      if (mounted && _service.plans.isEmpty) _service.loadPlans();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const RecommendationHeading(),
        const PaywallSample(),
        const SizedBox(height: AppSpace.cardGap),
        AyreCard(
          color: palette.subscriptionFill,
          borderColor: palette.subscriptionBorder,
          featured: true,
          notch: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text('Subscription', style: AppTypo.sectionTitle(t)),
              ),
              const SizedBox(height: AppSpace.xs),
              for (final benefit in PlanCompareCard.subscriptionBenefits)
                PaywallBenefitRow(benefit),
              const SizedBox(height: AppSpace.s8),
              Text('Weekly reports and Learn are free.', style: AppTypo.body(t)),
              const SizedBox(height: AppSpace.s13),
              ListenableBuilder(
                listenable: _service,
                builder: (context, _) {
                  final plan = _service.suggestedPlan;
                  if (plan == null && _service.busy) {
                    return const SkeletonBlock(width: 180, height: 18);
                  }
                  return AyreText(
                    plan?.offer ?? 'Plans and prices are shown before you pay.',
                    style: AppTypo.bodyStrong(t),
                  );
                },
              ),
              const SizedBox(height: AppSpace.s13),
              AyreButton(
                label: 'View plans',
                onPressed: () => PaywallScreen.open(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        const CardLessonLink.recommendation(),
      ],
    );
  }
}
