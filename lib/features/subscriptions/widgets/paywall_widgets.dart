import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/legal/research_disclosure.dart';
import 'package:ayre_scanner/features/legal/screens/privacy_policy_screen.dart';
import 'package:ayre_scanner/features/legal/screens/terms_screen.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_preview.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_style.dart';
import 'package:ayre_scanner/features/subscriptions/models/plan_choice.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/feedback/busy_indicator.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'plan_compare_card.dart';

part 'plan_options.dart';
part 'paywall_notice.dart';
part 'billing_summary.dart';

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
