import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Keep the feature descriptions identical on the introduction and paywall.
class PlanCompareCard extends StatelessWidget {
  const PlanCompareCard({super.key});

  static const freeBenefits = [
    'Weekly reports',
    'All lessons and calculators',
    'Glossary and practice',
  ];
  static const subscriptionBenefits = [
    'Current recommendations with entry, target and stop loss',
    "The analyst’s reasoning",
    'Alerts for new and revised recommendations',
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    const free = _Benefits(title: 'Free', items: freeBenefits);
    const paid = _Benefits(title: 'Subscription', items: subscriptionBenefits);
    return AyreCard(
      padding: const EdgeInsets.all(AppSpace.s13),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keep each column wide enough for its longest word.
          final minColumn = singleLineTextWidth(
            context,
            'recommendations',
            AppTypo.body(t),
          );
          if (constraints.maxWidth < minColumn * 2 + AppSpace.s26) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                free,
                Divider(height: AppSpace.s26, color: t.hairline),
                paid,
              ],
            );
          }
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(child: free),
                VerticalDivider(width: AppSpace.s26, color: t.hairline),
                const Expanded(child: paid),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Benefits extends StatelessWidget {
  const _Benefits({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.s8,
        children: [
          Semantics(
            header: true,
            child: AyreText(title, style: AppTypo.rowLabel(t)),
          ),
          for (final item in items)
            AyreText(item, style: AppTypo.body(t)),
        ],
      ),
    );
  }
}
