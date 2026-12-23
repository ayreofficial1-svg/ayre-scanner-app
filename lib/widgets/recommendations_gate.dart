import 'package:flutter/material.dart';

import '../services/market_data_service.dart';
import '../services/recommendation_access.dart';
import '../theme/app_theme.dart';
import 'ayre_components.dart';
import 'ayre_signals_section.dart';
import 'free_research_links.dart';
import 'locked_recommendations.dart';
import 'recommendation_heading.dart';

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
    this.forceColumns,
    this.sliverWrap,
    this.onOpenReports,
  });

  final MarketDataService marketData;
  final bool active;
  final SignalsSectionController? controller;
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
          forceColumns: forceColumns,
          sliverWrap: wrap,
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
  Widget build(BuildContext context) => Semantics(
    label: 'Checking access to recommendations',
    liveRegion: true,
    child: const SkeletonGroup(
      child: AyreCard(
        padding: EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBlock(width: 162, height: 20),
            SizedBox(height: AppSpace.xs),
            SkeletonBlock(),
            SizedBox(height: AppSpace.xs),
            SkeletonBlock(width: 188),
            SizedBox(height: AppSpace.s13),
            SkeletonBlock(height: 102, radius: AppRadius.control),
            SizedBox(height: AppSpace.s13),
            SkeletonBlock(
              height: AppShape.controlHeight,
              radius: AppRadius.control,
            ),
          ],
        ),
      ),
    ),
  );
}
