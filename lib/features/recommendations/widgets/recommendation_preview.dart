import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/recommendations/board/ayre_signals_section.dart';

/// The same fictional pick on locked Home and in the Plans sheet. Keep this
/// local to the preview, outside the live feed and the learning exercises.
class RecommendationPreview extends StatelessWidget {
  const RecommendationPreview({super.key});

  static const _example = Signal(
    symbol: 'EXAMPLE',
    name: 'Fictional Industries',
    rationale: 'Higher sales raised revenue. Material costs could reduce margins.',
    entryRange: (low: 248, high: 252),
    entry: 250,
    exitRange: (low: 278, high: 282),
    exitPrice: 280,
    stop: 235,
  );

  @override
  Widget build(BuildContext context) => const RecommendationCard.sample(
    signal: _example,
    showReason: true,
    publishedLayout: true,
  );
}
