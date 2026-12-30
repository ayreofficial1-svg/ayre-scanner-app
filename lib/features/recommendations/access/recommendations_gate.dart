import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/features/recommendations/board/ayre_signals_section.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_heading.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_style.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'free_research_links.dart';
import 'locked_recommendations.dart';
import 'recommendation_access.dart';

/// Chooses what Home shows in the Recommendations area:
///
///  * **unlocked** — the existing [SignalsSection], unchanged;
///  * **resolving** — a loading skeleton (never the locked panel while the
///    answer is still being worked out);
///  * **locked** — [LockedRecommendationsSection].
///
/// Takes the same inputs Home used to give [SignalsSection]. When the access
/// changes, the section is mounted or disposed here, so a locked device never
/// holds a live section (or its data) in memory.
class RecommendationsGate extends StatelessWidget {
  const RecommendationsGate({
    super.key,
    required this.marketData,
    this.active = true,
    this.controller,
    this.onlySignalKey,
    this.forceColumns,
    this.sliverWrap,
    this.onOpenReports,
  });

  final MarketDataService marketData;
  final bool active;
  final SignalsSectionController? controller;
  final String? onlySignalKey;
  final int? forceColumns;
  final Widget Function(Widget)? sliverWrap;

  /// Opens the free weekly reports from the locked section.
  final VoidCallback? onOpenReports;

  @override
  Widget build(BuildContext context) {
    final wrap = sliverWrap;
    Widget box(Widget child) =>
        wrap == null ? child : SliverToBoxAdapter(child: wrap(child));
    return ListenableBuilder(
      listenable: RecommendationAccess.instance,
      builder: (context, _) => switch (RecommendationAccess.instance.access) {
        RecommendationAccessState.unlocked => SignalsSection(
          key: const ValueKey('recommendations-unlocked'),
          marketData: marketData,
          active: active,
          controller: controller,
          onlySignalKey: onlySignalKey,
          forceColumns: forceColumns,
          sliverWrap: wrap,
          onOpenReports: onOpenReports,
        ),
        RecommendationAccessState.resolving => box(
          Column(
            key: const ValueKey('recommendations-resolving'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const RecommendationHeading(),
              const _AccessPlaceholder(),
              FreeResearchLinks(onOpenReports: onOpenReports),
            ],
          ),
        ),
        RecommendationAccessState.locked => box(
          LockedRecommendationsSection(
            key: const ValueKey('recommendations-locked'),
            onOpenReports: onOpenReports,
          ),
        ),
      },
    );
  }
}

/// Reserve one panel during the store check. No purchase prompt or live data
/// until access resolves, and the public links are already useful.
class _AccessPlaceholder extends StatelessWidget {
  const _AccessPlaceholder();

  @override
  Widget build(BuildContext context) => AyreCard(
    padding: RecommendationStyle.pickPadding(context),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            'Checking access to stock picks…',
            style: AppTypo.bodyStrong(context.tokens),
          ),
        ),
        const SizedBox(height: AppSpace.s13),
        SkeletonGroup(
          child: SkeletonBlock(
            height: RecommendationStyle.levelHeight(context) * 3,
            radius: AppSpace.md,
          ),
        ),
      ],
    ),
  );
}
